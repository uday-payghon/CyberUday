// Explicit R7C loopback lab. Reuses the R3 runner, R4 policy and R5 Auth emulator.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import {spawn,execFileSync} from 'node:child_process';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);

export async function runStaff(c) {
  const {root,output,env,sql,startBackend,stopBackend,freePort,logged,flutter,secrets}=c;
  const project='demo-cyberuday-r7c';
  const webPort=await freePort(),authPort=await freePort(),hubPort=await freePort(),loggingPort=await freePort();
  const origin=`http://127.0.0.1:${webPort}`;
  const config=path.join(output,'firebase-staff.json');
  fs.writeFileSync(config,JSON.stringify({emulators:{auth:{host:'127.0.0.1',port:authPort},hub:{host:'127.0.0.1',port:hubPort},
    logging:{host:'127.0.0.1',port:loggingPort},ui:{enabled:false},singleProjectMode:true}}));
  const emulator=spawn('/usr/local/bin/firebase',['emulators:start','--only','auth','--project',project,'--config',config],
    {cwd:output,env:{PATH:'/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin',HOME:output,CI:'true',FIREBASE_CLI_DISABLE_UPDATE_CHECK:'true'},stdio:'ignore'});
  let server,browser;
  const users={};
  const incident=crypto.randomUUID(),team=crypto.randomUUID(),cell=crypto.randomUUID(),other=crypto.randomUUID(),provenance=crypto.randomUUID();
  try {
    let ready=false;
    for(let n=0;n<120;n++){
      if(emulator.exitCode!==null)throw Error('Dedicated Auth emulator exited.');
      try{if((await fetch(`http://127.0.0.1:${authPort}/emulator/v1/projects/${project}/config`)).ok){ready=true;break;}}catch{}
      await new Promise(r=>setTimeout(r,500));
    }
    assert.ok(ready,'Local Auth emulator unavailable; no fallback.');
    const helper=path.join(output,'keychain-account');
    await logged('/usr/bin/swiftc',[path.join(root,'scripts/local/keychain-account.swift'),'-o',helper],'keychain-compile.log');
    const accountSpecs=[['analyst','team.analyst@cyberuday.test','team-analyst'],['lead','team.lead@cyberuday.test','team-lead'],['reviewer','cell.reviewer@cyberuday.test','cell-reviewer']];
    for(const [kind,email,alias]of accountSpecs){
      // Private stdout pipe only. Never put a password in process arguments/files.
      const service=`CyberUday.R7C.local.${alias}`;
      const password=execFileSync(helper,[service,email],{stdio:['ignore','pipe','ignore'],timeout:60000}).toString();
      secrets.add(password);assert.ok(password.length>=32,'Strong Keychain password required.');
      const r=await fetch(`http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator-only`,{
        method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});
      assert.equal(r.status,200,'Local account provisioning failed.');const data=await r.json();
      secrets.add(data.idToken);secrets.add(data.refreshToken);
      users[kind]={email,password,uid:data.localId,token:data.idToken,service};
    }
    assert.equal(new Set(Object.values(users).map(u=>u.password)).size,3);
    env.FIREBASE_AUTH_EMULATOR_HOST=`127.0.0.1:${authPort}`;
    const api=await startBackend('api-staff.log',[
      '--spring.profiles.active=local,postgres-local,referrals-local,auth-emulator-local',
      '--cyber-uday.trusted-api.local-test-auth.enabled=false',
      '--cyber-uday.trusted-api.local-test-backend-identity.enabled=false',
      '--cyber-uday.trusted-api.firebase-id-token.enabled=true',
      `--cyber-uday.trusted-api.firebase-id-token.project-id=${project}`,
      `--cyber-uday.local-browser-origin=${origin}`]);
    assert.equal(sql("SELECT string_agg(version,',' ORDER BY installed_rank) FROM flyway_schema_history WHERE success"),'1,2,3,4,5');
    sql(`INSERT INTO trusted_referral_incident VALUES ('${incident}','${team}','${cell}','PARTIAL','UNKNOWN','HIGH','{}');`);
    for(const [kind,org,type]of [['analyst',team,'TEAM'],['lead',team,'TEAM'],['reviewer',cell,'EXTERNAL_REVIEWER']]){
      const uid=users[kind].uid;assert.match(uid,/^[A-Za-z0-9:_-]{1,128}$/);
      sql(`INSERT INTO trusted_principal(principal_uid,state,provenance) VALUES ('${uid}','ACTIVE','${provenance}');
        INSERT INTO trusted_organization_membership(principal_uid,organization_id,operational_role,state,provenance) VALUES ('${uid}','${org}','${type}','ACTIVE','${provenance}');
        INSERT INTO trusted_referral_grant(actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES ('${uid}','${incident}','${org}','${type}','ACTIVE','${provenance}');`);
    }
    const build=path.join(output,'staff-web');
    const defines=['--dart-define=CYBER_UDAY_LOCAL_STAFF=true',`--dart-define=CYBER_UDAY_LOCAL_STAFF_API=${api}`,
      `--dart-define=CYBER_UDAY_LOCAL_STAFF_AUTH_PORT=${authPort}`,`--dart-define=CYBER_UDAY_LOCAL_STAFF_PROJECT=${project}`,
      '--dart-define=CYBER_UDAY_TEAM_DEMO=true','--dart-define=CYBER_UDAY_CELL_DEMO=true'];
    await logged(flutter,['--suppress-analytics','build','web','--debug','--no-web-resources-cdn',
      '--target','lib/dev/local_staff/local_staff_main.dart','--output',build,...defines],'staff-debug-build.log');
    let served=build;
    server=http.createServer((req,res)=>{
      const file=path.resolve(served,'.'+new URL(req.url,origin).pathname);
      if(!file.startsWith(served+path.sep)&&file!==served){res.writeHead(403).end();return;}
      const target=file===served||file.endsWith(path.sep)?path.join(file,'index.html'):file;
      try{const bytes=fs.readFileSync(target);res.setHeader('Cache-Control','no-store');res.setHeader('Content-Type',({'.html':'text/html','.js':'application/javascript','.wasm':'application/wasm','.json':'application/json','.png':'image/png','.woff2':'font/woff2'})[path.extname(target)]||'application/octet-stream');res.end(bytes);}catch{res.writeHead(404).end();}
    });
    await new Promise(r=>server.listen(webPort,'127.0.0.1',r));
    const {chromium}=require('playwright');
    browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
    const errors=[],blocked=[];
    async function pageAt(route){
      const context=await browser.newContext({viewport:{width:1280,height:1100}});
      await context.route('**/*',r=>{const u=new URL(r.request().url());if(u.hostname==='127.0.0.1'||u.hostname==='www.gstatic.com')return r.continue();blocked.push(u.origin);return r.abort();});
      const page=await context.newPage();page.on('pageerror',e=>errors.push(e.message));
      await page.goto(origin+'/#'+route);await semantics(page);return page;
    }
    async function semantics(p){
      // Chrome may restore accessibility automatically after a same-context reload.
      await p.waitForFunction(()=>document.querySelector('flt-semantics-placeholder')||document.querySelector('flt-semantics-host'),{},{timeout:120000});
      const s=p.locator('flt-semantics-placeholder');if(await s.count())await s.evaluate(e=>e.click());
    }
    async function login(p,kind,success=true){
      async function type(field,value){await field.click();await p.keyboard.press('ArrowRight');await p.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));await p.keyboard.press('ControlOrMeta+A');await p.keyboard.type(value,{delay:10});}
      await type(p.getByRole('textbox',{name:'Email address',exact:true}),users[kind].email);
      await type(p.getByRole('textbox',{name:'Password',exact:true}),users[kind].password);
      // Existing CyberButton exposes a wrapper and an inner tappable semantic.
      await p.getByRole('button',{name:'Sign in',exact:true}).last().click();
      if(success)await p.getByText(kind==='reviewer'?'Local collaboration review':'Local Team operations',{exact:true}).waitFor({timeout:30000});
      else await p.getByText('Local access denied. Active membership and a case grant are required for this portal.',{exact:true}).waitFor({timeout:30000});
    }
    async function click(p,label,expected='Confirmed by local backend'){
      await p.getByRole('button',{name:label,exact:true}).click();
      await p.getByText(expected,{exact:true}).waitFor({timeout:30000});
    }
    const analyst=await pageAt('/login/team');await login(analyst,'analyst');console.log('R7C browser: Team Analyst login verified.');
    await click(analyst,'Create local test referral');
    await analyst.getByText('Server status: submitted',{exact:true}).waitFor();
    assert.equal(sql('SELECT count(*) FROM trusted_referral'),'1');
    const lead=await pageAt('/login/team');await login(lead,'lead');await lead.getByText('Authorized referrals: 1',{exact:true}).waitFor();console.log('R7C browser: Team Lead login verified.');
    const reviewer=await pageAt('/login/cyber-cell');await login(reviewer,'reviewer');console.log('R7C browser: Cell Reviewer login verified.');
    await reviewer.getByText('Server status: submitted',{exact:true}).waitFor();
    await click(reviewer,'Start local review');await click(reviewer,'Request local information');
    await click(analyst,'Reload authorized records');await analyst.getByText('Server status: informationRequested',{exact:true}).waitFor();
    await click(analyst,'Record local response');
    await click(reviewer,'Reload authorized records');await reviewer.getByText('Server status: responseRecorded',{exact:true}).waitFor();
    await lead.getByRole('button',{name:'Reload authorized records',exact:true}).click();await lead.getByText('Server status: responseRecorded',{exact:true}).waitFor();
    assert.equal(sql('SELECT workflow_version FROM trusted_referral'),'4');
    assert.equal(sql('SELECT count(*) FROM trusted_referral_activity'),'4');
    console.log('R7C browser: real referral / review / information / response persisted.');
    const ref=sql('SELECT referral_id FROM trusted_referral');
    const call=(kind,method,suffix,body)=>fetch(api+'api/referrals'+suffix,{method,headers:{Authorization:'Bearer '+users[kind].token,
      'Content-Type':'application/json','Idempotency-Key':crypto.randomUUID(),'X-Role':'STAFF','X-Organization':other},body:body?JSON.stringify(body):undefined});
    assert.equal((await fetch(api+'api/referrals/session')).status,401);
    assert.equal((await fetch(api+'api/referrals/session',{headers:{Authorization:'Bearer invalid-local-token'}})).status,401);
    assert.equal((await call('lead','POST','/'+ref+'/actions',{action:'START_REVIEW',expectedVersion:4})).status,403);
    assert.equal((await call('reviewer','POST','',{incidentId:incident})).status,403);
    assert.equal((await call('analyst','POST','',{incidentId:crypto.randomUUID()})).status,403);
    // Correct identity + wrong portal never opens another organization workspace.
    const wrongPortal=await pageAt('/login/cyber-cell');await login(wrongPortal,'analyst',false);
    const citizen=await pageAt('/');await login(citizen,'analyst',false);
    await lead.getByRole('button',{name:'Sign out local account',exact:true}).click();
    await lead.getByRole('textbox',{name:'Email address',exact:true}).waitFor();
    await lead.goto(origin+'/#/team/local');await semantics(lead);
    await lead.getByRole('textbox',{name:'Email address',exact:true}).waitFor();
    await login(lead,'lead');
    await lead.reload();await semantics(lead);await lead.getByRole('textbox',{name:'Email address',exact:true}).waitFor();
    console.log('R7C browser: portal, sign-out and refresh boundaries verified.');
    sql(`UPDATE trusted_referral_grant SET state='REVOKED',updated_at=clock_timestamp() WHERE actor_uid='${users.reviewer.uid}'`);
    await reviewer.getByRole('button',{name:'Reload authorized records',exact:true}).click();
    await reviewer.getByRole('textbox',{name:'Email address',exact:true}).waitFor({timeout:30000});
    assert.equal((await call('reviewer','GET','/session')).status,403);
    sql(`UPDATE trusted_organization_membership SET state='SUSPENDED',updated_at=clock_timestamp() WHERE principal_uid='${users.analyst.uid}'`);
    await analyst.getByRole('button',{name:'Reload authorized records',exact:true}).click();
    await analyst.getByRole('textbox',{name:'Email address',exact:true}).waitFor({timeout:30000});
    assert.equal((await call('analyst','GET','/session')).status,403);
    sql(`UPDATE trusted_organization_membership SET state='REVOKED',updated_at=clock_timestamp() WHERE principal_uid='${users.lead.uid}'`);
    assert.equal((await call('lead','GET','/session')).status,403);
    assert.equal(sql('SELECT count(*) FROM trusted_referral_activity'),'4');
    const audit=sql("SELECT json_agg(a)::text FROM trusted_api_authorization_audit_event a");
    for(const value of secrets)assert.ok(!audit.includes(value),'Audit must exclude credentials.');
    assert.ok(Number(sql("SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'"))>=8);
    const auditCount=sql('SELECT count(*) FROM trusted_api_authorization_audit_event');
    console.log('R7C browser: membership/grant revocation and audit checks verified.');
    assert.deepEqual(errors,[]);
    assert.ok(!blocked.includes('https://identitytoolkit.googleapis.com'),'Production Auth must not be contacted.');
    // Reset only owned synthetic provisioning rows for the usable local lab.
    sql(`DELETE FROM trusted_referral_grant;DELETE FROM trusted_organization_membership;`);
    for(const [kind,org,type]of [['analyst',team,'TEAM'],['lead',team,'TEAM'],['reviewer',cell,'EXTERNAL_REVIEWER']]){
      sql(`INSERT INTO trusted_organization_membership(principal_uid,organization_id,operational_role,state,provenance) VALUES ('${users[kind].uid}','${org}','${type}','ACTIVE','${crypto.randomUUID()}');
        INSERT INTO trusted_referral_grant(actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES ('${users[kind].uid}','${incident}','${org}','${type}','ACTIVE','${crypto.randomUUID()}');`);
    }
    for(const [kind,route]of [['analyst','/login/team'],['lead','/login/team'],['reviewer','/login/cyber-cell']]){
      const p=await pageAt(route);await login(p,kind);await p.getByText('Server status: responseRecorded',{exact:true}).waitFor();
      await p.waitForTimeout(650); // Let the existing Flutter route transition finish.
      await p.screenshot({path:path.join(output,kind+'-authorized.png'),fullPage:true});
    }
    const release=path.join(output,'staff-release-canary');
    await logged(flutter,['--suppress-analytics','build','web','--release','--no-web-resources-cdn','--target','lib/dev/local_staff/local_staff_main.dart','--output',release,...defines],'staff-release-canary.log');
    served=release;
    const denied=await browser.newContext();let sensitiveRequests=0;
    await denied.route('**/*',r=>{const u=new URL(r.request().url());if(u.port===String(authPort)||u.origin===api.slice(0,-1))sensitiveRequests++;return u.origin===origin?r.continue():r.abort();});
    const rp=await denied.newPage();await rp.goto(origin);await semantics(rp);await rp.getByText('Integration unavailable',{exact:true}).waitFor();
    assert.equal(sensitiveRequests,0);served=build;
    await browser.close();browser=undefined;
    const verification={result:'PASS',project,accountCount:3,realBrowser:'Google Chrome / macOS',realFirebaseEmulator:true,
      realPostgres:true,workflow:'responseRecorded',workflowVersion:4,activity:4,auditCount:Number(auditCount),
      logins:{analyst:true,lead:true,reviewer:true},membershipAndGrantRevocation:true,wrongPortalDenied:true,citizenRouteDenied:true,
      forgedRoleDenied:true,refreshReturnsLogin:true,signOutBlocksRoute:true,releaseFlagBlocked:true,pageErrors:0,
      networkPolicy:'Only loopback services and public gstatic SDK assets allowed',
      note:'Negative-test provisioning rows reseeded locally afterward; Team Lead uses existing TEAM policy, no administrator privilege.'};
    fs.writeFileSync(path.join(output,'staff-verification.json'),JSON.stringify(verification,null,2));
    const launch=[flutter,'run','--debug','-d','web-server','--web-hostname','127.0.0.1','--web-port',String(webPort),
      '--target','lib/dev/local_staff/local_staff_main.dart',...defines];
    const runtime={pid:process.pid,output,web:origin,api,authPort,project,incident,teamOrganization:team,receivingOrganization:cell,
      teamLogin:origin+'/#/login/team',cellLogin:origin+'/#/login/cyber-cell',flutterCommand:launch,
      accounts:accountSpecs.map(([kind,email])=>({email,keychainService:users[kind].service})),verification};
    fs.writeFileSync(path.join(output,'staff-runtime.json'),JSON.stringify(runtime,null,2));
    console.log(JSON.stringify({staffLocalReady:true,runtime:path.join(output,'staff-runtime.json'),web:origin,api,
      teamLogin:runtime.teamLogin,cellLogin:runtime.cellLogin,verification}));
    await new Promise(resolve=>{process.once('SIGTERM',resolve);process.once('SIGINT',resolve);});
    return verification;
  } finally {
    if(browser)await browser.close();
    if(server)await new Promise(r=>server.close(r));
    await stopBackend();delete env.FIREBASE_AUTH_EMULATOR_HOST;
    if(emulator.exitCode===null)await new Promise(resolve=>{const timer=setTimeout(()=>emulator.kill('SIGKILL'),10000);emulator.once('exit',()=>{clearTimeout(timer);resolve();});emulator.kill('SIGINT');});
    for(const u of Object.values(users)){u.password='';u.token='';}
  }
}
