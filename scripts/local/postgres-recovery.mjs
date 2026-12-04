// Synthetic, opt-in recovery rehearsal. No production target or standalone entry.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {spawnSync} from 'node:child_process';

export async function runRecovery(c) {
  const {env,sql,run,containerId,sourceDatabase,controlDatabase,config,fixtures,
    startBackend,stopBackend,secrets,output,root}=c;
  const restored=`${sourceDatabase}_restored`,invalid=`${sourceDatabase}_invalid`;
  for(const db of [sourceDatabase,restored,invalid])assert.match(db,/^trusted_api_[a-z0-9_]{1,50}$/);
  const dump=path.join(output,'r6b.dump'),bad=path.join(output,'invalid.dump');
  const report={sourceDatabase,restoredDatabase:restored,production:false};
  const digest=bytes=>crypto.createHash('sha256').update(bytes).digest('hex');
  const execArgs=(tool,db,extra)=>['exec','--env','PGPASSWORD',containerId,tool,
    '--host','127.0.0.1','--username',env.POSTGRES_USER,'--dbname',db,...extra];
  const tables=JSON.parse(sql("SELECT json_agg(tablename ORDER BY tablename) FROM pg_tables WHERE schemaname='public'",sourceDatabase));
  function snapshot(db) {
    const state={};
    for(const table of tables){
      assert.match(table,/^[a-z_]+$/);
      const data=sql(`SELECT coalesce(jsonb_agg(to_jsonb(t) ORDER BY to_jsonb(t)::text),'[]'::jsonb) FROM ${table} t`,db);
      for(const secret of secrets)assert.ok(!data.includes(secret),'Recovery dataset must exclude runtime credentials.');
      state[table]={rows:JSON.parse(data).length,sha256:digest(data)};
    }
    // pg_dump may normalize equivalent CHECK expression casts. Compare stable
    // structural metadata, then exercise restored checks/FKs/uniqueness below.
    state.constraints=sql("SELECT coalesce(jsonb_agg(jsonb_build_array(c.conname,c.contype,c.convalidated,c.conrelid::regclass::text,c.confrelid::regclass::text,c.conkey,c.confkey,c.confupdtype,c.confdeltype,c.condeferrable,c.condeferred) ORDER BY c.conname),'[]'::jsonb) FROM pg_constraint c JOIN pg_namespace n ON n.oid=c.connamespace WHERE n.nspname='public'",db);
    return state;
  }
  function relationships(db) {
    assert.equal(sql(`SELECT count(*) FROM trusted_referral r JOIN trusted_referral_incident i ON i.incident_id=r.incident_id
      WHERE r.team_organization=i.team_organization AND r.receiving_organization=i.receiving_organization`,db),'2');
    assert.equal(sql('SELECT count(*) FROM trusted_referral_activity a LEFT JOIN trusted_referral r USING(referral_id) WHERE r.referral_id IS NULL',db),'0');
    assert.equal(sql('SELECT count(*) FROM trusted_api_idempotency i LEFT JOIN trusted_referral r ON r.referral_id::text=i.operation_reference WHERE r.referral_id IS NULL',db),'0');
    assert.equal(sql("SELECT string_agg(version, ',' ORDER BY installed_rank) FROM flyway_schema_history WHERE success",db),'1,2,3,4,5');
  }
  let api=config.origin;
  async function request(actor,method,suffix,body,key) {
    const response=await fetch(api+'api/referrals'+suffix,{method,redirect:'error',signal:AbortSignal.timeout(10000),
      headers:{...(actor?{Authorization:'Bearer '+fixtures[actor]}:{}),...(body?{'Content-Type':'application/json','Idempotency-Key':key}:{})},
      ...(body?{body:JSON.stringify(body)}:{})});
    return {status:response.status,body:await response.json()};
  }
  const keyA=crypto.randomUUID(),keyB=crypto.randomUUID();
  const action=(actor,id,action,version)=>request(actor,'POST',`/${id}/actions`,{action,expectedVersion:version},crypto.randomUUID());
  try {
    let a=await request('team','POST','',{incidentId:config.incident},keyA);
    let b=await request('team','POST','',{incidentId:config.concurrentIncident},keyB);
    assert.equal(a.status,200);assert.equal(b.status,200);
    a=await action('reviewer',a.body.referralId,'START_REVIEW',1);assert.equal(a.status,200);
    a=await action('reviewer',a.body.referralId,'REQUEST_INFORMATION',2);assert.equal(a.status,200);
    assert.equal(a.body.status,'INFORMATION_REQUESTED');assert.equal(a.body.workflowVersion,3);
    const idA=a.body.referralId,idB=b.body.referralId;
    const verifier=fs.readFileSync(path.join(root,'services/trusted-api/src/main/java/in/cyberuday/trustedapi/auth/LocalTestTokenVerifier.java'),'utf8');
    const unknown=[...verifier.matchAll(/case "([^"\r\n]+)"\s*-> identity\("([^"\r\n]+)"/g)].find(m=>m[2]==='local-unknown');
    assert.ok(unknown);fixtures.revokedPrincipal=unknown[1];secrets.add(unknown[1]);
    // Only local controlled setup may provision; there is no public grant endpoint.
    const provenance=crypto.randomUUID();
    sql(`INSERT INTO trusted_principal(principal_uid,state,provenance) VALUES
      ('local-citizen','ACTIVE','${provenance}'),('local-unknown','REVOKED','${provenance}');
      INSERT INTO trusted_organization_membership(principal_uid,organization_id,operational_role,state,provenance) VALUES
      ('local-citizen','${config.teamOrganization}','TEAM','REVOKED','${provenance}'),
      ('local-citizen','${config.wrongOrganization}','EXTERNAL_REVIEWER','SUSPENDED','${provenance}'),
      ('local-unknown','${config.teamOrganization}','TEAM','ACTIVE','${provenance}');
      INSERT INTO trusted_referral_grant(actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES
      ('local-citizen','${config.incident}','${config.teamOrganization}','TEAM','ACTIVE','${provenance}'),
      ('local-unknown','${config.incident}','${config.teamOrganization}','TEAM','ACTIVE','${provenance}'),
      ('local-reviewer','${config.concurrentIncident}','${config.receivingOrganization}','EXTERNAL_REVIEWER','REVOKED','${provenance}');`);
    for(const actor of ['citizen','wrongOrganization','revokedPrincipal'])assert.equal((await request(actor,'GET','/'+idA)).status,403);
    assert.equal((await request('reviewer','GET','/'+idB)).status,403);
    await stopBackend(); // Quiesced fixture: no audit/app writes during snapshot.
    const source=snapshot(sourceDatabase);relationships(sourceDatabase);
    assert.equal(source.trusted_referral.rows,2);assert.equal(source.trusted_referral_activity.rows,4);
    assert.equal(source.trusted_api_idempotency.rows,4);assert.ok(source.trusted_api_authorization_audit_event.rows>0);
    const start=performance.now();
    run('docker',execArgs('pg_dump',sourceDatabase,['--format=custom','--no-owner','--no-acl','--file=/tmp/r6b.dump']));
    run('docker',['cp',containerId+':/tmp/r6b.dump',dump]);fs.chmodSync(dump,0o600);
    report.backupMs=Math.round(performance.now()-start);
    const bytes=fs.readFileSync(dump);assert.ok(bytes.length>0);assert.equal(bytes.subarray(0,5).toString(),'PGDMP');
    report.backupBytes=bytes.length;report.backupSha256=digest(bytes);
    const listing=run('docker',['exec',containerId,'pg_restore','--list','/tmp/r6b.dump']);
    for(const name of tables)assert.ok(listing.includes(name));
    report.archiveTocVerified=true;
    sql(`CREATE DATABASE ${restored}; CREATE DATABASE ${invalid};`,controlDatabase);
    assert.equal(sql("SELECT count(*) FROM pg_tables WHERE schemaname='public'",restored),'0');
    const restoreStart=performance.now();
    run('docker',execArgs('pg_restore',restored,['--exit-on-error','--single-transaction','--no-owner','--no-acl','/tmp/r6b.dump']));
    report.restoreMs=Math.round(performance.now()-restoreStart);
    assert.deepEqual(snapshot(restored),source);relationships(restored);
    for(const invalidSql of [
      `UPDATE trusted_referral SET analysis_status='INVALID' WHERE referral_id='${idA}'`,
      "UPDATE trusted_organization_membership SET state='INVALID'",
      "INSERT INTO trusted_api_idempotency SELECT * FROM trusted_api_idempotency",
      `INSERT INTO trusted_referral_activity VALUES ('${crypto.randomUUID()}','${crypto.randomUUID()}',
        'CREATE','local-staff','SUBMITTED',1,CURRENT_TIMESTAMP,'${crypto.randomUUID()}')`,
    ]) assert.throws(()=>sql(invalidSql,restored));
    assert.deepEqual(snapshot(restored),source);
    report.restoredConstraintNegativeChecks=4;
    report.foreignKeyRelationshipsVerified=true;report.flyway='1,2,3,4,5';
    report.exactTableComparison=Object.fromEntries(Object.entries(source).filter(([k])=>k!=='constraints').map(([k,v])=>[k,v.rows]));
    report.allRowsValuesAndConstraintsMatch=true;
    report.memberships=JSON.parse(sql("SELECT json_object_agg(state,n) FROM (SELECT state,count(*) n FROM trusted_organization_membership GROUP BY state) s",restored));
    report.grants=JSON.parse(sql("SELECT json_object_agg(state,n) FROM (SELECT state,count(*) n FROM trusted_referral_grant GROUP BY state) s",restored));
    fs.writeFileSync(bad,'Invalid PostgreSQL backup fixture',{mode:0o600});run('docker',['cp',bad,containerId+':/tmp/r6b-invalid.dump']);
    const failure=spawnSync('docker',execArgs('pg_restore',invalid,['--exit-on-error','--single-transaction','/tmp/r6b-invalid.dump']),{env,encoding:'utf8'});
    assert.notEqual(failure.status,0);assert.match(failure.stderr,/not appear to be a valid archive|input file|header/i);
    assert.equal(sql("SELECT count(*) FROM pg_tables WHERE schemaname='public'",invalid),'0');
    report.invalidArchiveDetected=true;
    env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL=env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL.replace('/'+sourceDatabase,'/'+restored);
    secrets.add(env.CYBER_UDAY_TRUSTED_API_POSTGRES_URL);
    const recoverStart=performance.now();api=await startBackend('api-restored.log');
    assert.equal((await request('team','GET','/'+idA)).body.workflowVersion,3);
    assert.equal((await request('reviewer','GET','/'+idA)).status,200);
    for(const actor of ['citizen','wrongOrganization','revokedPrincipal']){
      assert.equal((await request(actor,'GET','/'+idA)).status,403);
      assert.equal((await action(actor,idA,'RECORD_RESPONSE',3)).status,403);
    }
    assert.equal((await request('reviewer','GET','/'+idB)).status,403);
    assert.equal((await request(null,'GET','')).status,401);
    const replay=await request('team','POST','',{incidentId:config.incident},keyA);
    assert.equal(replay.status,200);assert.equal(replay.body.referralId,idA);assert.equal(replay.body.workflowVersion,3);
    assert.equal((await request('team','POST','',{incidentId:config.concurrentIncident},keyA)).status,409);
    assert.equal((await action('reviewer',idA,'START_REVIEW',1)).status,409);
    assert.equal(sql('SELECT count(*) FROM trusted_referral_activity',restored),'4');
    assert.equal(sql('SELECT count(*) FROM trusted_api_idempotency',restored),'4');
    const oldAudit=JSON.parse(sql('SELECT json_agg(event_id ORDER BY event_id) FROM trusted_api_authorization_audit_event',sourceDatabase));
    const newAudit=new Set(JSON.parse(sql('SELECT json_agg(event_id) FROM trusted_api_authorization_audit_event',restored)));
    assert.ok(oldAudit.every(id=>newAudit.has(id)));
    const permitted=await action('team',idA,'RECORD_RESPONSE',3);
    assert.equal(permitted.status,200);assert.equal(permitted.body.status,'RESPONSE_RECORDED');assert.equal(permitted.body.workflowVersion,4);
    assert.equal((await request('reviewer','GET',`/${idA}/activity`)).body.length,4);
    assert.equal(sql('SELECT count(*) FROM trusted_referral',restored),'2');
    assert.equal(sql('SELECT count(*) FROM trusted_referral_activity',restored),'5');
    assert.equal(sql('SELECT count(*) FROM trusted_api_idempotency',restored),'5');
    relationships(restored);report.apiRestartAndSecurityVerificationMs=Math.round(performance.now()-recoverStart);
    report.postRestore={authorization:'PASS',revocation:'PASS',idempotency:'PASS',versionConflict:'PASS',newPermittedOperation:'PASS',priorAuditPreserved:true};
    report.result='PASS';return report;
  } finally {
    await stopBackend();
    for(const file of [dump,bad])if(fs.existsSync(file))fs.unlinkSync(file);
    report.backupArtifactsDeleted=!fs.existsSync(dump)&&!fs.existsSync(bad);
    // Container-side artifacts disappear only with this task's owned container.
  }
}
