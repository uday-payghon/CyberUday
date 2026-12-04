# Hosted pilot

`hosted-pilot` is the only active profile for this service. It cannot be combined with other profiles, test identity, the Firebase Auth emulator, or startup Flyway. Default, local, and existing production profiles do not expose pilot routes.

## API boundary

- `GET /health` is public process liveness. `GET /readiness` is public database readiness; it returns 503 without configuration details when the restricted PostgreSQL session or its permission checks fail.
- `GET /api/pilot/session` and `GET /api/pilot/capabilities` require a real `cyber-uday-20` Firebase ID token and an explicitly enrolled UID. An empty enrollment denies all access. There are no pilot writes, citizen incident submissions, staff actions, or referral routes.
- The verifier uses only the published Google Secure Token certificates, with exact project issuer/audience, RS256, signature, issuer times, and bounded input. Invalid credentials return a generic 401. No Admin service key, credential exchange, or Firebase Auth emulator trust is used. This verifies token validity, not Firebase account disablement or token revocation. Keep enrollment limited to controlled pilot accounts and remove affected UIDs from configuration.
- The existing server authorization evaluator checks enrollment. Allowed requests require a successful append-only PostgreSQL audit. Non-enrolled authenticated requests are denied and audited without returning their UID, claims, or login details. Invalid tokens are rejected before audit database access.

## Render review

Use [render.pilot.yaml](render.pilot.yaml) as a review proposal only. Importing a Blueprint can deploy even with auto-deploy off. Set Render's managed `PORT` normally. The container runs as UID 10001 with an exec-form Java entrypoint; the constrained JVM defaults are in the Dockerfile. Use `/health` for platform liveness and require a 200 from `/readiness` before accepting pilot traffic, so a temporary database outage does not cause restart loops.

External settings, with no secrets in source control:

| Name | Required purpose |
| --- | --- |
| `SPRING_PROFILES_ACTIVE` | Exactly `hosted-pilot`. |
| `CYBER_UDAY_PILOT_DB_HOST` | Reviewed Mumbai Supabase session pooler hostname only. |
| `CYBER_UDAY_PILOT_DB_PROJECT_REF` | Reviewed staging project reference; user is derived as `cyber_uday_runtime.<project-ref>`. |
| `CYBER_UDAY_PILOT_DB_PASSWORD` | Runtime-role password from the approved secret store. Never use the migration or project administrator password. |
| `CYBER_UDAY_PILOT_DB_CA_PATH` | Absolute path to the verified Supabase CA mounted as a Render secret file. |
| `CYBER_UDAY_PILOT_ALLOWED_UIDS` | Comma-separated server-approved test UIDs, at most 16; empty denies all. |

The datasource fixes port 5432 (session pooler), schema `trusted_api`, TLS `verify-full`, a three-connection pool, a four-second pool wait, and finite driver/statement timeouts. Follow the separate migration workflow for any future change. This profile never runs Flyway or modifies Supabase project settings. Do not point it at a database other than the reviewed staging project.

Before a pilot rollout, verify a successful sign-in using a dedicated nonprivileged account with the Founder, confirm approved and unapproved UID behavior, and read back audit rows. Do not put an ID token or database credential into a shell argument, shared log, document, or Git tree. Render Free performance measurements from a local container are not a guarantee of provider startup or uptime.
