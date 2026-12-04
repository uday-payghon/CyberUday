# Cyber Uday Trusted API

Non-production skeleton for the Cyber Uday trusted authentication and authorization boundary.

## Scope

This module currently provides safe health/readiness endpoints, immutable
authentication context, fail-closed authorization infrastructure, and
non-production security test endpoints. It supports two explicitly separated
identity-verification modes:

- `local`: a double-gated, fixed fixture-token verifier for local tests only.
- `firebase-test`: Firebase Admin SDK ID-token verification through Application
  Default Credentials and an explicitly configured non-production project ID.

The Firebase Admin Java SDK dependency is `com.google.firebase:firebase-admin:9.7.0`.
It is used only for Firebase Auth ID-token verification. This service has no
Firestore, Storage, PostgreSQL, Redis, provider, migration, or business-data
integration.

## Profile separation

`local` accepts only fixed opaque fixture values and only when
`local-test-auth.enabled=true`. The default profile rejects them.

`firebase-test` never falls back to fixtures. It requires both an explicitly
selected profile and `CYBER_UDAY_TRUSTED_API_FIREBASE_PROJECT_ID`; credentials
are loaded only through Application Default Credentials at verification time.
Missing configuration or credentials produces a generic authentication failure.

No credential file, private key, raw bearer token, or token claim value is
stored by this module. Only UID, token timing, and a narrow allowlist of
verified custom-claim names cross into the immutable authentication context.
The verifier requests Firebase Admin revocation checking when
`check-revoked=true`; it does not invent a separate revocation mechanism.

Production deployment is not enabled. No Firebase data API is initialized.

## Staging configuration safety

The default profile exposes no fixture authentication, backend fixture identity,
test endpoints, or database connection. `local` is the only profile that enables
those local fixtures. `postgres-local` is deliberately local-only: it must be
selected with `local`, supplied with all three `CYBER_UDAY_TRUSTED_API_POSTGRES_*`
environment values, and may connect only to a loopback database whose name begins
with `trusted_api_`. Missing configuration and unsafe targets fail startup without
logging the URL or credentials.

`staging`, `production`, and `prod` reject `local`, `postgres-local`, and
`firebase-test`, as well as any enabled local fixture property. `firebase-test`
never falls back to local fixture token verification. A future staging deployment
must provide a separately reviewed external identity configuration, a private
database target, secret-manager supplied credentials, health monitoring, and a
migration rehearsal. Production deployment is not configured.

For an isolated local PostgreSQL check, start a disposable loopback-only database
named `trusted_api_<suffix>`, pass its URL, user, and password only as process
environment variables, and run `mvn -Dtest=PostgresPersistenceIntegrationTest test`.
The integration test runs Flyway from an empty schema and cleans its test tables;
it must never receive a shared or production target.

## Container and future staging deployment

`Dockerfile` builds the service in a Java 21 Maven stage and runs the resulting
JAR with a pinned Java 21 JRE as an unprivileged user. It contains no credentials,
local configuration, test sources, Git history, or build output from the host.
The service binds to `PORT` when supplied, otherwise port `8080`; `/health` is a
liveness signal and `/readiness` is a bounded dependency signal that returns
`503` when a configured local PostgreSQL dependency becomes unavailable.

Build a local image from this directory with:

```bash
docker build --tag cyber-uday-trusted-api:local .
```

For a future staging deployment, provide only externally managed configuration:

- a private PostgreSQL connection with a dedicated staging database and a
  migration rehearsal;
- injected database and trusted-service identity secrets, never image layers or
  repository files;
- TLS termination and controlled ingress in front of the service;
- structured logs, metrics, health/readiness monitoring, and alerting.

No registry, hosting vendor, service identity, staging database, production
profile, or production deployment is configured by this repository.

## Authentication versus authorization

Authentication establishes a verified identity and a narrowly derived trusted
role. Authorization is a separate, deterministic policy decision for a
specific resource and action. A valid identity is not automatically staff, a
known UID is not permission to access another user's data, and client headers,
body fields, query parameters, email addresses, or UI state never grant a
role.

The policy vocabulary is intentionally typed and persistence-independent:

- Roles: `CITIZEN`, `STAFF`, `BACKEND`
- Actions: `READ`, `CREATE`, `UPDATE`, `DELETE`, `ASSIGN`, `REVIEW`,
  `MODERATE`, `EXECUTE`, `CONFIGURE`
- Resources: `USER_PROFILE`, `CYBER_INCIDENT`, `INCIDENT_EVIDENCE`, `REPORT`,
  `THREAT`, `EMERGENCY_ACTION`, `CYBER_NEWS`, `ADMIN_CONFIGURATION`,
  `AUDIT_RECORD`
- Policies: `OWNER_ONLY`, `STAFF_ONLY`, `ASSIGNED_STAFF`, `SYSTEM_ONLY`,
  `BACKEND_ONLY`
- Purposes: `SELF_SERVICE`, `INCIDENT_INVESTIGATION`, `SAFETY_RESPONSE`,
  `REPORTING`, `ADMINISTRATION`, `SYSTEM_ANALYSIS`
- Sensitivity: `LOW`, `MEDIUM`, `HIGH`, `CRITICAL`

Ownership, assignment, purpose, and sensitivity are represented by
`TrustedResourceMetadata`, which has no HTTP binding path. A future resource
repository or trusted business layer must construct it from trusted state;
request payloads cannot nominate their own owner, staff assignee, purpose, or
sensitivity. Missing or ambiguous metadata fails closed. `HIGH` and `CRITICAL`
resources require stricter policies than ordinary owner/staff access.

The evaluator returns an internal `ALLOW`/`DENY` decision with a safe reason
category for server diagnostics. HTTP callers receive only generic `401` for
missing/invalid authentication or `403 {"error":"forbidden"}` for a denied
authorization decision. It never returns policy detail that could disclose the
existence or shape of another user's resource.

## Trusted resource metadata boundary

Protected endpoints now obtain authorization metadata through the
`ResourceMetadataRepository` boundary using a server-selected resource type and
resource identity. Controllers cannot construct trusted ownership, assignment,
purpose, or sensitivity from client-supplied input. A missing or unknown lookup
returns no metadata and is denied with the same generic `403` response as any
other authorization failure.

`LocalResourceMetadataRepository` is an in-memory, profile-gated set of
deterministic fixtures used only for tests and local development. It is not a
production database implementation. A future server-controlled repository may
replace it, but Firestore, relational databases, Redis, Storage, migrations,
and production persistence remain intentionally deferred.

## Trusted backend service identity boundary

`BACKEND` is separate from every Firebase user identity. A user token can only
produce a citizen or staff context; neither a token claim nor a request header,
body field, query parameter, or UI value can promote it to `BACKEND`.

The service has a separate `BackendIdentityVerifier` boundary. Only the
`local` profile with `local-test-backend-identity.enabled=true` enables its one
deterministic local test identity, transported through the distinct
`Authorization: Backend ...` scheme. It is useful only for automated tests and
localhost smoke checks. Invalid, unknown, missing, or default-profile backend
identity attempts fail closed with generic `401`.

The default and `firebase-test` profiles use an explicitly unavailable backend
verifier. No production credential format, service account, IAM integration,
networked service authentication, or backend deployment has been implemented.

## Authorization audit event boundary

Authorization audit events are observational only. The
`AuthorizationPolicyEvaluator` remains the single policy authority: it decides
first, then `AuthorizationAuditRecorder` emits a bounded immutable event for
the resulting allow or deny decision. Audit writers cannot return, amend, or
override a policy result.

Events contain only typed decision metadata: generated event/correlation IDs,
timestamp, verified UID or verified backend service identity where available,
role, resource type and server-selected resource ID, action, purpose,
sensitivity, and the existing typed denial reason. They never contain bearer
tokens, backend credentials, authorization headers, request bodies, arbitrary
claims, or sensitive resource content.

`InMemoryAuthorizationAuditWriter` is an append-only local-only sink for tests
and localhost checks. Non-local profiles use an explicitly unavailable writer;
write failures are logged with bounded metadata but do not change the policy
decision. Production audit persistence, event infrastructure, and retention
policy are intentionally deferred. There is no public audit-event HTTP endpoint.

Under the explicit non-production `postgres-local` profile,
`PostgresAuthorizationAuditWriter` replaces the in-memory writer. Flyway applies
`V2__create_local_authorization_audit_events.sql` to create an append-only
authorization-observation table with typed, bounded columns for allow/deny
events, verified actor identity, trusted resource/action metadata, denial reason,
timestamp, and correlation ID. It does not store tokens, credentials, headers,
request bodies, arbitrary claims, or narratives. A failed database write is
reported only through the recorder's bounded warning log; it is never treated as
persisted and can neither grant nor revoke access.

## Request security and idempotency boundary

State-changing endpoints can use an opaque idempotency key to prevent duplicate
execution. Keys never establish identity or authorization; their scope is built
from the verified server-side identity, and the request fingerprint uses only
bounded, allowlisted operation metadata. Server-generated correlation IDs are
tracing identifiers only and are shared with authorization audit events. The
current store is bounded, in-memory, and available only under the `local`
profile. Production persistence is intentionally deferred. Missing or invalid
keys, conflicting reuse, and store failures fail closed, and unauthorized
requests do not reserve keys.

## Local transaction and persistence boundary

`StateChangingTransactionBoundary` is the contract used after successful
authorization for a future durable mutation. It binds idempotency reservation
and repository mutation into one transaction: a duplicate does not mutate, a
conflict does not mutate, and a mutation failure removes its reservation before
returning `FAILURE`. `StateChangingOperationRepository` is the corresponding
server-side persistence boundary. The current implementations are synchronized
in-memory fixtures under the `local` profile only. They are not suitable for
production durability, distributed transactions, or replay protection across
process restarts.

## Local PostgreSQL persistence

The `postgres-local` profile supplies a non-production PostgreSQL implementation
of the existing S2.9 repository and transaction contracts. Activate it together
with `local`, then provide `CYBER_UDAY_TRUSTED_API_POSTGRES_URL`,
`CYBER_UDAY_TRUSTED_API_POSTGRES_USERNAME`, and
`CYBER_UDAY_TRUSTED_API_POSTGRES_PASSWORD` through the local environment.
These values are intentionally not stored in application configuration.

Flyway applies `V1__create_local_state_change_tables.sql`, which creates the
actor-scoped idempotency table and local test-mutation table. The PostgreSQL
transaction boundary inserts or reads the idempotency row and creates the
mutation in one database transaction. Duplicate fingerprints return a duplicate
result without a mutation; differing fingerprints return a conflict; and an
exception rolls back both the reservation and mutation.

This profile is local-only and is not a production deployment design. It has no
production database connection, credentials, migration execution, or hosting
configuration. Real PostgreSQL verification requires a separately supplied
local PostgreSQL instance or an available Testcontainers/Docker environment.

## Local test endpoints

Only under the `local` profile, the following verification endpoints exist:

- `GET /api/test/authenticated` requires a valid local fixture identity.
- `GET /api/test/staff` requires the trusted `STAFF` role.
- `GET` or `POST /api/test/owner` uses fixed server-side owner metadata;
  request JSON and headers are ignored for authorization.
- `GET /api/test/assigned-staff` uses fixed server-side high-sensitivity
  assignment metadata.
- `GET /api/test/backend` requires the separate trusted `BACKEND` identity.
- `GET /api/test/unknown-resource` proves an absent repository result fails
  closed for an authenticated caller.
- `POST /api/test/idempotent-operation?operation=PROFILE_NOTE` is a local-only
  counter operation demonstrating authorized reservation, safe replay, and
  conflict behavior. It performs no business mutation.

These endpoints contain no production data and are not business workflows.

## Non-production boundary

THIS AUTHORIZATION LAYER IS NOT YET CONNECTED TO PRODUCTION DATA. It does not
connect to Firestore, Storage, PostgreSQL, Redis, migrations, threat
intelligence, or incident persistence. It does not issue production claims,
enable App Check, deploy, or create credentials. The local backend fixture is
only a test identity; production service-to-service authentication is not
implemented.

## Local validation

Use Java 21-compatible tooling and run:

```bash
mvn test
```

The test suite activates the `local` profile internally. Do not add real
tokens, service-account files, or secrets to this module.

## S4.1 local referral foundation

The referral API is disabled by default. It requires **all three** profiles:
`local,postgres-local,referrals-local`, the existing explicit disposable localhost
PostgreSQL environment configuration, and Flyway migrations V1-V3. Unsafe staging/
production combinations still fail startup. No production enablement is configured.

`POST /api/referrals` accepts only an opaque `incidentId`. Trusted incident metadata
supplies receiving scope, priority, analysis snapshot and up to 16 UUID evidence
references. No endpoint provisions incidents, grants, roles, or organizations.
The isolated integration tests are currently the only provider of these fixtures.

`GET /api/referrals`, `GET /api/referrals/{id}` and `GET /api/referrals/{id}/activity`
require verified identities plus server-owned, per-incident organization grants.
Citizens cannot access these records. Existing STAFF verification is required for
Team operations; a separate external-reviewer identity and receiving-organization
grant are required for reviews. The external identity fixture is accepted only by
the existing explicitly gated local verifier. Firebase verification does not map
this fixture claim or fall back to it. No government/officer identity is provisioned.

`POST /api/referrals/{id}/actions` accepts typed `action` and `expectedVersion`:
`START_REVIEW`, `REQUEST_INFORMATION` (reviewer), or `RECORD_RESPONSE` (Team).
The lifecycle is SUBMITTED -> UNDER_REVIEW -> INFORMATION_REQUESTED ->
RESPONSE_RECORDED -> UNDER_REVIEW. These are internal workflow states, never
official police acceptance. Responses are typed acknowledgements, not narratives
or evidence uploads. Unknown/incomplete analysis can never become LOW implicitly;
Java/SQL also reject uncertain LOW snapshots to match CyberIncident.

All mutations require a UUID `Idempotency-Key`. The existing transaction boundary
now accepts an opaque-reference mutation callback and uses the same actor-scoped
idempotency table. Reservations, referral changes and mandatory business activity
commit together. Exact replays reauthorize and return the current record without
another mutation. Reusing a key for a different operation conflicts; a different
key cannot bypass incident uniqueness. Row locking, expected workflow versions,
and locked case/grant rechecks guard concurrent changes. Failures roll back all
business writes and reservations. No second transaction or authorization engine
was introduced. The existing authorization audit recorder remains observational;
write failures are safely logged and never grant denied access. Business activity
is separate from authorization observations and must persist for a mutation to
succeed. Lists/history are bounded to 100 entries; production pagination remains
deferred. Error responses contain only stable generic categories.

With an isolated PostgreSQL 16.8 test database and the existing environment
variables supplied privately, run:

```sh
mvn -Dtest=PostgresPersistenceIntegrationTest,ReferralPostgresIntegrationTest test
mvn test
mvn package
```

Without explicit database configuration, real-engine tests skip rather than
connecting anywhere. Use a new disposable test database, never shared/production
data. Integration tests intentionally reset their test tables. Flutter CP2 is
unchanged and not connected. Production identity/grant lifecycle, least-privilege
database identities, durable audit operations, migration approval, staging/TLS,
pagination/abuse controls, and reviewed client integration remain future gates.

## Local staff passkeys (not a production authentication service)

The explicit `passkeys-local` profile requires `local,postgres-local,referrals-local,auth-emulator-local`.
It is rejected with staging/production/prod/release profiles. Use a `demo-*` Auth
emulator project and loopback database/API/emulator only. The exact browser origin
must be `http://localhost:<port>` with RP ID `localhost`; IP-address RP IDs are not
used. The API and emulator still bind to `127.0.0.1`. No cloud signing/IAM fallback
is implemented or permitted.

Flutter's existing local entrypoint additionally requires debug mode,
`CYBER_UDAY_LOCAL_STAFF=true` and `CYBER_UDAY_LOCAL_PASSKEYS=true`. The passkey button
appears only after a matching local backend capability response and browser platform
authenticator support. Email/password remains available. Release staff login views
show unavailable access without operational password/passkey inputs. This source
change does not alter any already-hosted preview or approved release artifact.

Enrollment: password sign-in within five minutes -> existing Firebase verified UID
-> existing R4 membership AND case grant -> one-time 120-second server challenge
-> platform WebAuthn ceremony with required user verification -> Yubico server
verification -> V5 public-key metadata. At most five active keys per UID are allowed.
No fingerprint, password, raw attestation, bearer token, email or role is stored in
the passkey table. An opaque stable user handle identifies the verified account.

Login: discoverable passkey -> one-time server challenge -> verified origin, RP ID,
challenge, credential owner, signature and user-verification flags -> live R4 scope
check -> existing Firebase Admin SDK emulator custom token for that same UID, with
no staff claims -> named, isolated Firebase client app -> the existing ID-token
verifier and referral authorization again. Citizen sessions and synthetic demo
sessions are not used. Revoked membership/grants deny subsequent API requests.

Challenges are bounded (128 outstanding; 60 issues/minute), held only in process,
and consumed even on invalid finishes. Restart invalidates them. This deliberately
single-process local service is not a distributed production challenge store.
Credential counters persist; revoked keys cannot authenticate. Re-enrollment and
key revocation require fresh password authentication. If a passkey is lost or
cancelled, use password login; do not invent client-only recovery privileges.
Database/emulator reset requires re-provisioning and re-enrollment. Authentication
emulator tokens remain inherently unsuitable for any production trust boundary.

Run the isolated synthetic three-account test with existing tools (no production credentials):

```sh
JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" \
CYBER_UDAY_R3_MAVEN="<existing Maven executable>" \
CYBER_UDAY_R3_FLUTTER=flutter \
node scripts/local/referral-full-stack.mjs --run-passkeys
```

The runner reuses PostgreSQL 16.8, Flyway V1-V5, Firebase Auth emulator, the Flutter
local staff entrypoint and installed Chrome. Test credentials are random, in memory,
and not printed. It removes only its disposable container/services. It uses a CDP
virtual platform authenticator: **passing it does not verify physical Mac Touch ID**.
Physical verification requires a separately running local lab on the exact configured
localhost origin, password-authenticated enrollment, a real macOS user-verification
prompt, sign-out, passkey sign-in and server scope verification. No raw fingerprint
is ever exposed to the application. The browser/OS may offer another platform
verification method, so the UI correctly says passkey rather than promising Touch ID.

Verifier: [Yubico java-webauthn-server](https://github.com/Yubico/java-webauthn-server),
pinned to 2.10.1 (includes the credential-owner assertion security fix).
Identity exchange: [Firebase custom-token flow](https://firebase.google.com/docs/auth/admin/create-custom-tokens).
Local trust: [Firebase Authentication emulator](https://firebase.google.com/docs/emulator-suite/connect_auth).
Documentation checked 11 November 2026. Production passkeys, real staff provisioning,
hardware verification, durable distributed challenge/rate-limit storage and independent
security review remain separate gates; no production service is enabled here.
