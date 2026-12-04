// Local opt-in runner. No application registration, real identities or cloud APIs.
// JAVA_HOME=<existing Java 21> CYBER_UDAY_R3_MAVEN=<mvn executable>
// CYBER_UDAY_R3_FLUTTER=<flutter executable> node scripts/local/referral-full-stack.mjs --run-local
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import net from 'node:net';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {spawn, spawnSync} from 'node:child_process';

const browserMode = process.argv.slice(2).join(' ') === '--run-browser';
const recoveryMode = process.argv.slice(2).join(' ') === '--run-recovery';
const staffMode = process.argv.slice(2).join(' ') === '--run-staff';
const passkeyMode = process.argv.slice(2).join(' ') === '--run-passkeys';
if (!passkeyMode && !staffMode && !browserMode && !recoveryMode && process.argv.slice(2).join(' ') !== '--run-local') {
  console.log('Explicit local integration only: supply --run-local and existing Java/Maven/Flutter paths.');
  process.exit(0);
}
process.umask(0o077);
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const api = path.join(root, 'services/trusted-api');
const javaHome = process.env.JAVA_HOME;
assert.ok(javaHome, 'Select an existing Java 21 JDK through JAVA_HOME.');
const java = path.join(javaHome, 'bin/java');
const maven = process.env.CYBER_UDAY_R3_MAVEN || 'mvn';
const flutter = process.env.CYBER_UDAY_R3_FLUTTER || 'flutter';
const env = Object.fromEntries(['PATH', 'HOME', 'TMPDIR', 'LANG', 'LC_ALL', 'SYSTEMROOT']
  .filter(key => process.env[key]).map(key => [key, process.env[key]]));
env.JAVA_HOME = javaHome;
env.PATH = `${javaHome}/bin${path.delimiter}${env.PATH || ''}`;
env.FLUTTER_SUPPRESS_ANALYTICS = 'true';
const secrets = new Set();
const redact = value => {
  let text = String(value);
  for (const secret of secrets) text = text.split(secret).join('<redacted>');
  return text;
};
const output = fs.mkdtempSync(path.join(os.tmpdir(), 'cyberuday-r3-'));
fs.chmodSync(output, 0o700);
const report = {output, productionConnectivity: false, mockedHttp: false};
let containerId, backend;
const name = `cyberuday-r3-${crypto.randomBytes(8).toString('hex')}`;
const database = `trusted_api_r3_${crypto.randomBytes(8).toString('hex')}`;
const httpDatabase = `${database}_http`;
env.POSTGRES_DB = database;
env.POSTGRES_USER = `r3_${crypto.randomBytes(8).toString('hex')}`;
env.POSTGRES_PASSWORD = crypto.randomBytes(32).toString('hex');
env.PGPASSWORD = env.POSTGRES_PASSWORD;
secrets.add(env.POSTGRES_PASSWORD);
const image = 'postgres:16.8-alpine@sha256:3b057e1c2c6dfee60a30950096f3fab33be141dbb0fdd7af3d477083de94166c';
const fixtureSource = fs.readFileSync(path.join(api,
  'src/main/java/in/cyberuday/trustedapi/auth/LocalTestTokenVerifier.java'), 'utf8');
const fixtureByActor = new Map([...fixtureSource.matchAll(/case "([^"\r\n]+)"\s*-> identity\("([^"\r\n]+)"/g)]
  .map(match => [match[2], match[1]]));
const fixtures = Object.fromEntries(Object.entries({team: 'local-staff', reviewer: 'local-reviewer',
  citizen: 'local-citizen', wrongOrganization: 'local-unassigned-staff'})
  .map(([kind, actor]) => {
    const bearer = fixtureByActor.get(actor);
    assert.ok(bearer, 'The existing server fixture must exist.');
    secrets.add(bearer);
    return [kind, bearer];
  }));

function run(command, args, options = {}) {
  const result = spawnSync(command, args, {cwd: root, env, encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024, timeout: 120000, ...options});
  if (result.status !== 0) throw new Error(redact(`${path.basename(command)} failed: ${result.stderr || result.error || 'nonzero exit'}`));
  return result.stdout.trim();
}

async function logged(command, args, log, extra = {}, cwd = root) {
  const child = spawn(command, args, {cwd, env: {...env, ...extra}, stdio: ['ignore', 'pipe', 'pipe']});
  const chunks = [];
  child.stdout.on('data', data => chunks.push(data));
  child.stderr.on('data', data => chunks.push(data));
  const result = await new Promise((resolve, reject) => {
    const timer = setTimeout(() => child.kill('SIGKILL'), 600000);
    child.once('error', error => {clearTimeout(timer); reject(error);});
    child.once('close', code => {clearTimeout(timer); resolve(code);});
  });
  fs.writeFileSync(path.join(output, log), redact(Buffer.concat(chunks).toString()), {mode: 0o600});
  assert.equal(result, 0, `Local command failed; inspect protected ${log}.`);
}

function sql(query, db = httpDatabase) {
  assert.ok(containerId && /^[a-f0-9]{64}$/.test(containerId));
  return run('docker', ['exec', '--interactive', '--env', 'PGPASSWORD', containerId,
    'psql', '--host', '127.0.0.1', '--username', env.POSTGRES_USER, '--dbname', db,
    '--no-psqlrc', '--set', 'ON_ERROR_STOP=1', '--tuples-only', '--no-align', '--file', '-'], {input: query});
}

async function freePort() {
  const server = net.createServer();
  await new Promise((resolve, reject) => {server.once('error', reject); server.listen(0, '127.0.0.1', resolve);});
  const port = server.address().port;
  await new Promise(resolve => server.close(resolve));
  return port;
}

async function stopBackend() {
  const child = backend;
  if (!child) return;
  if (child.exitCode === null && child.signalCode === null) {
    await new Promise(resolve => {
      const timer = setTimeout(() => child.kill('SIGKILL'), 15000);
      child.once('exit', () => {clearTimeout(timer); resolve();});
      child.kill('SIGTERM');
    });
  }
  backend = undefined;
}

async function startBackend(logName, extraArgs = []) {
  const port = await freePort();
  const origin = `http://127.0.0.1:${port}/`;
  const logPath = path.join(output, logName);
  backend = spawn(java, ['-jar', path.join(api, 'target/trusted-api-0.0.1-SNAPSHOT.jar'),
    '--spring.profiles.active=local,postgres-local,referrals-local',
    '--server.address=127.0.0.1', `--server.port=${port}`, ...extraArgs],
  {cwd: api, env, stdio: ['ignore', 'pipe', 'pipe']});
  const chunks = [];
  backend.stdout.on('data', data => chunks.push(data));
  backend.stderr.on('data', data => chunks.push(data));
  backend.once('exit', () => fs.writeFileSync(logPath, redact(Buffer.concat(chunks).toString()), {mode: 0o600}));
  backend.once('error', () => {});
  for (let attempt = 0; attempt < 120; attempt++) {
    if (backend.exitCode !== null || backend.signalCode !== null) throw new Error('Local API startup failed.');
    try {
      const response = await fetch(`${origin}readiness`, {redirect: 'error', signal: AbortSignal.timeout(1000)});
      const body = await response.json();
      if (response.ok && body.application === 'APPLICATION_READY') return origin;
    } catch { /* The owned local process may still be starting. */ }
    await new Promise(resolve => setTimeout(resolve, 500));
  }
  throw new Error('Local API readiness did not pass.');
}

const configPath = path.join(output, 'runtime-fixtures.json');
const config = {kind: 'R3_DISPOSABLE_LOCAL_ONLY', fixtures,
  incident: crypto.randomUUID(), concurrentIncident: crypto.randomUUID(),
  missingGrantIncident: crypto.randomUUID(), conflictIncident: crypto.randomUUID(),
  teamOrganization: crypto.randomUUID(), receivingOrganization: crypto.randomUUID(),
  wrongOrganization: crypto.randomUUID(), evidence: crypto.randomUUID()};

function databaseEvidence() {
  const counts = JSON.parse(sql(`SELECT json_build_object(
    'referrals', (SELECT count(*) FROM trusted_referral),
    'activity', (SELECT count(*) FROM trusted_referral_activity),
    'idempotency', (SELECT count(*) FROM trusted_api_idempotency),
    'allowAudit', (SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='ALLOW'),
    'denyAudit', (SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'))`));
  assert.equal(counts.referrals, 2);
  assert.equal(counts.activity, 5);
  assert.equal(counts.idempotency, 5);
  assert.ok(counts.allowAudit > 0 && counts.denyAudit > 0);
  assert.equal(sql(`SELECT count(*) FROM trusted_referral WHERE incident_id IN
    ('${config.missingGrantIncident}', '${config.conflictIncident}')`), '0');
  const auditText = sql("SELECT coalesce(json_agg(a)::text, '[]') FROM trusted_api_authorization_audit_event a");
  for (const secret of secrets) assert.ok(!auditText.includes(secret), 'Audit must not contain credentials.');
  const events = JSON.parse(auditText);
  const fields = new Set(['event_id','event_type','occurred_at','actor_type','actor_identity',
    'trusted_role','resource_type','resource_id','action','purpose','sensitivity','decision','denial_reason','correlation_id']);
  for (const event of events) {
    assert.deepEqual(new Set(Object.keys(event)), fields);
    for (const value of Object.values(event)) if (typeof value === 'string') assert.ok(value.length <= 128);
    assert.ok(event.correlation_id);
  }
  assert.ok(events.some(e => e.actor_type === 'CITIZEN' && e.decision === 'DENY'));
  assert.ok(events.some(e => e.actor_type === 'EXTERNAL_REVIEWER' && e.decision === 'ALLOW'));
  assert.ok(events.some(e => e.actor_type === 'STAFF' && e.decision === 'ALLOW'));
  return counts;
}

try {
  const version = spawnSync(java, ['-version'], {encoding: 'utf8', env});
  assert.match(version.stderr, /version "21\./, 'Use an existing Java 21 JDK.');
  report.java = version.stderr.split('\n')[0];
  run('docker', ['info', '--format', '{{.ServerVersion}}']);
  const context = JSON.parse(run('docker', ['context', 'inspect']));
  assert.ok(context[0].Endpoints.docker.Host.startsWith('unix://'), 'A local Docker socket is required.');
  run('docker', ['image', 'inspect', image]);
  containerId = run('docker', ['run', '--pull=never', '--rm', '--detach', '--name', name,
    '--label', 'cyberuday.task=r3-full-stack', '--publish', '127.0.0.1::5432',
    '--tmpfs', '/var/lib/postgresql/data:rw,nosuid,noexec,size=384m',
    '--env', 'POSTGRES_DB', '--env', 'POSTGRES_USER', '--env', 'POSTGRES_PASSWORD', image]);
  let ready = false;
  for (let attempt = 0; attempt < 60; attempt++) {
    try { if (sql('SELECT 1', database) === '1') {ready = true; break;} } catch {}
    await new Promise(resolve => setTimeout(resolve, 500));
  }
  assert.ok(ready, 'Disposable PostgreSQL failed readiness.');
  const bindings = JSON.parse(run('docker', ['inspect', '--format', '{{json .NetworkSettings.Ports}}', containerId]))['5432/tcp'];
  assert.equal(bindings.length, 1); assert.equal(bindings[0].HostIp, '127.0.0.1');
  const port = bindings[0].HostPort;
  env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL = `jdbc:postgresql://127.0.0.1:${port}/${database}`;
  env.CYBER_UDAY_TRUSTED_API_POSTGRES_USERNAME = env.POSTGRES_USER;
  env.CYBER_UDAY_TRUSTED_API_POSTGRES_PASSWORD = env.POSTGRES_PASSWORD;
  secrets.add(env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL);
  console.log('Running Maven package and real PostgreSQL regression tests.');
  const started = Date.now();
  await logged(maven, ['--offline', '--batch-mode', '--no-transfer-progress', 'package'], 'maven-package.log', {}, api);
  // Reuse the existing stdlib XML report convention; ignore stale reports.
  const summary = run('python3', ['-c', `import json, pathlib, sys, xml.etree.ElementTree as ET
reports = pathlib.Path(sys.argv[1])
suites = [ET.parse(p).getroot() for p in reports.glob('TEST-*.xml') if p.stat().st_mtime * 1000 >= float(sys.argv[2]) - 2000]
totals = {k: sum(int(s.get(k, 0)) for s in suites) for k in ['tests','failures','errors','skipped']}
real = [s for s in suites if s.get('name','').endswith(('PostgresPersistenceIntegrationTest','ReferralPostgresIntegrationTest','OrganizationalIdentityHttpIntegrationTest'))]
assert len(real) == 3 and sum(int(s.get('tests',0)) for s in real) >= 24
assert all(int(s.get(k,0)) == 0 for s in real for k in ['failures','errors','skipped'])
assert totals['tests'] >= 108 and all(totals[k] == 0 for k in ['failures','errors','skipped'])
totals['realPostgresTests'] = sum(int(s.get('tests',0)) for s in real)
print(json.dumps(totals))`, path.join(api, 'target/surefire-reports'), String(started)]);
  report.maven = JSON.parse(summary);
  sql(`CREATE DATABASE ${httpDatabase}`, database);
  assert.equal(sql("SELECT count(*) FROM information_schema.tables WHERE table_schema='public'"), '0');
  env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL = `jdbc:postgresql://127.0.0.1:${port}/${httpDatabase}`;
  secrets.add(env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL);
  if (passkeyMode) {
    const {runPasskeys} = await import('./staff-passkeys.mjs');
    report.passkeys = await runPasskeys({root, output, env, sql, startBackend, stopBackend, freePort, logged, flutter, secrets});
    report.result = 'PASS';
  } else if (staffMode) {
    const {runStaff} = await import('./staff-local.mjs');
    report.staff = await runStaff({root, output, env, sql, startBackend, stopBackend, freePort, logged, flutter, secrets});
    report.result = 'PASS';
  } else if (browserMode) {
    const {runBrowser} = await import('./referral-browser.mjs');
    report.browser = await runBrowser({root, output, env, sql, startBackend, stopBackend, freePort, logged, flutter, secrets});
    report.result = 'PASS';
  } else {
  config.origin = await startBackend('api-first.log');
  report.migrations = sql("SELECT string_agg(version, ',' ORDER BY installed_rank) FROM flyway_schema_history WHERE success");
  assert.equal(report.migrations, '1,2,3,4,5');
  report.postgres = sql("SELECT current_setting('server_version')");
  assert.match(report.postgres, /^16\.8/);
  const incidents = [config.incident, config.concurrentIncident, config.missingGrantIncident, config.conflictIncident];
  sql(incidents.map(id => `INSERT INTO trusted_referral_incident VALUES ('${id}', '${config.teamOrganization}',
    '${config.receivingOrganization}', 'PARTIAL', 'UNKNOWN', 'URGENT', ARRAY['${config.evidence}']::uuid[])`).join(';') + ';' +
    `INSERT INTO trusted_referral_grant (actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES
    ('local-staff','${config.incident}','${config.teamOrganization}','TEAM','ACTIVE','${crypto.randomUUID()}'),
    ('local-reviewer','${config.incident}','${config.receivingOrganization}','EXTERNAL_REVIEWER','ACTIVE','${crypto.randomUUID()}'),
    ('local-unassigned-staff','${config.incident}','${config.wrongOrganization}','TEAM','ACTIVE','${crypto.randomUUID()}'),
    ('local-staff','${config.concurrentIncident}','${config.teamOrganization}','TEAM','ACTIVE','${crypto.randomUUID()}'),
    ('local-staff','${config.conflictIncident}','${config.teamOrganization}','TEAM','ACTIVE','${crypto.randomUUID()}');
    INSERT INTO trusted_principal (principal_uid,state,provenance)
      SELECT DISTINCT actor_uid,'ACTIVE','${crypto.randomUUID()}'::uuid FROM trusted_referral_grant;
    INSERT INTO trusted_organization_membership (principal_uid,organization_id,operational_role,state,provenance)
      SELECT DISTINCT actor_uid,organization_id,actor_type,'ACTIVE','${crypto.randomUUID()}'::uuid FROM trusted_referral_grant;`);
  if (recoveryMode) {
    const {runRecovery} = await import('./postgres-recovery.mjs');
    report.recovery = await runRecovery({root, output, env, sql, run, containerId,
      sourceDatabase: httpDatabase, controlDatabase: database, config, fixtures,
      startBackend, stopBackend, secrets});
    report.result = 'PASS';
  } else {
  fs.writeFileSync(configPath, JSON.stringify(config), {mode: 0o600});
  const flutterArgs = ['--suppress-analytics', 'test', 'test/referral_real_http_integration_test.dart',
    '--dart-define=CYBER_UDAY_R3_HTTP=true', '--reporter', 'expanded'];
  console.log('Running Flutter repository against actual loopback HTTP.');
  await logged(flutter, flutterArgs, 'flutter-http-workflow.log',
    {CYBER_UDAY_R3_CONFIG: configPath, CYBER_UDAY_R3_PHASE: 'workflow'});
  report.beforeRestart = databaseEvidence();
  await stopBackend();
  config.origin = await startBackend('api-restarted.log');
  fs.writeFileSync(configPath, JSON.stringify(config), {mode: 0o600});
  await logged(flutter, flutterArgs, 'flutter-http-restart.log',
    {CYBER_UDAY_R3_CONFIG: configPath, CYBER_UDAY_R3_PHASE: 'restart'});
  report.afterRestart = databaseEvidence();
  assert.equal(report.afterRestart.referrals, report.beforeRestart.referrals);
  assert.equal(report.afterRestart.activity, report.beforeRestart.activity);
  report.realHttpPhasesPassed = 2;
  report.backendBoundToLoopback = true;
  report.authentication = 'Existing server-controlled synthetic fixture verifier only; no Firebase production verification.';
  report.result = 'PASS';
  }
  }
} catch (error) {
  report.result = 'FAIL'; report.failure = redact(error.message);
  process.exitCode = 1;
} finally {
  await stopBackend();
  if (containerId) {
    try {
      const label = run('docker', ['inspect', '--format', '{{index .Config.Labels "cyberuday.task"}}', containerId]);
      assert.equal(label, 'r3-full-stack');
      run('docker', ['rm', '--force', '--volumes', containerId]);
      const exists = spawnSync('docker', ['inspect', containerId], {env, stdio: 'ignore'}).status === 0;
      assert.equal(exists, false);
      report.disposableDatabaseRemoved = true;
    } catch (error) {report.cleanupFailure = redact(error.message); process.exitCode = 1;}
  }
  if (fs.existsSync(configPath)) fs.unlinkSync(configPath);
  report.runtimeFixtureFileRemoved = !fs.existsSync(configPath);
  fs.writeFileSync(path.join(output, 'result.json'), JSON.stringify(report, null, 2), {mode: 0o600});
  console.log(JSON.stringify(report, null, 2));
}
