// Called only by the explicit local R3 runner's --run-browser mode.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import {spawn} from 'node:child_process';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);

export async function runBrowser(c) {
  const {root,output,env,sql,startBackend,stopBackend,freePort,logged,flutter,secrets}=c;
  const authPort=await freePort(), webPort=await freePort(), hubPort=await freePort(), loggingPort=await freePort();
  const project='demo-cyberuday-r5', webOrigin=`http://127.0.0.1:${webPort}`;
  const config=path.join(output,'firebase.json');
  fs.writeFileSync(config,JSON.stringify({emulators:{auth:{host:'127.0.0.1',port:authPort},
    hub:{host:'127.0.0.1',port:hubPort},logging:{host:'127.0.0.1',port:loggingPort},ui:{enabled:false},singleProjectMode:true}}));
  const emulator=spawn('/usr/local/bin/firebase',['emulators:start','--only','auth','--project',project,'--config',config],
    {cwd:output,env:{PATH:'/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin',HOME:output,CI:'true',FIREBASE_CLI_DISABLE_UPDATE_CHECK:'true'},stdio:'ignore'});
  let browser,server;
  try {
    let ready=false;
    for(let i=0;i<120;i++) {
      if(emulator.exitCode!==null)throw Error('Auth emulator exited before readiness.');
      try {const r=await fetch(`http://127.0.0.1:${authPort}/emulator/v1/projects/${project}/config`);if(r.ok){ready=true;break;}}catch{}
      await new Promise(r=>setTimeout(r,500));
    }
    assert.ok(ready,'Genuine Auth emulator unavailable; no fixture fallback.');
    const users={};
    for(const role of ['team','reviewer','outsider','citizen']) {
      const email=`${role}-${crypto.randomUUID()}@example.test`,password=crypto.randomBytes(24).toString('hex');
      secrets.add(password);
      const r=await fetch(`http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator-only`,{
        method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});
      assert.equal(r.status,200);const data=await r.json();secrets.add(data.idToken);secrets.add(data.refreshToken);
      users[role]={email,password,uid:data.localId};
    }
    env.FIREBASE_AUTH_EMULATOR_HOST=`127.0.0.1:${authPort}`;
    const api=await startBackend('api-emulator.log',[
      '--spring.profiles.active=local,postgres-local,referrals-local,auth-emulator-local',
      '--cyber-uday.trusted-api.local-test-auth.enabled=false',
      '--cyber-uday.trusted-api.local-test-backend-identity.enabled=false',
      '--cyber-uday.trusted-api.firebase-id-token.enabled=true',
      `--cyber-uday.trusted-api.firebase-id-token.project-id=${project}`,
      `--cyber-uday.local-browser-origin=${webOrigin}`]);
    assert.equal(sql("SELECT string_agg(version, ',' ORDER BY installed_rank) FROM flyway_schema_history WHERE success"),'1,2,3,4,5');
    const incident=crypto.randomUUID(),team=crypto.randomUUID(),cell=crypto.randomUUID(),other=crypto.randomUUID(),provenance=crypto.randomUUID();
    sql(`INSERT INTO trusted_referral_incident VALUES ('${incident}','${team}','${cell}','PARTIAL','UNKNOWN','HIGH','{}');`);
    for(const [role,org,type]of [['team',team,'TEAM'],['reviewer',cell,'EXTERNAL_REVIEWER'],['outsider',other,'TEAM']]) {
      const uid=users[role].uid;assert.match(uid,/^[A-Za-z0-9:_-]{1,128}$/);
      sql(`INSERT INTO trusted_principal(principal_uid,state,provenance) VALUES ('${uid}','ACTIVE','${provenance}');
        INSERT INTO trusted_organization_membership(principal_uid,organization_id,operational_role,state,provenance) VALUES ('${uid}','${org}','${type}','ACTIVE','${provenance}');
        INSERT INTO trusted_referral_grant(actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES ('${uid}','${incident}','${org}','${type}','ACTIVE','${provenance}');`);
    }
    const preflight=origin=>fetch(`${api}api/referrals`,{method:'OPTIONS',headers:{Origin:origin,
      'Access-Control-Request-Method':'POST','Access-Control-Request-Headers':'authorization,content-type,idempotency-key'}});
    assert.equal((await preflight(webOrigin)).status,204);
    assert.equal((await preflight('https://untrusted.invalid')).status,403);
    assert.equal((await fetch(`${api}api/referrals`,{method:'OPTIONS',headers:{Origin:webOrigin,'Access-Control-Request-Method':'POST','Access-Control-Request-Headers':'x-forged-role'}})).status,403);
    const build=path.join(output,'web');
    await logged(flutter,['--suppress-analytics','build','web','--debug','--no-web-resources-cdn',
      '--target','test/support/referral_browser_harness.dart','--output',build,
      '--dart-define=CYBER_UDAY_R5_BROWSER=true',`--dart-define=CYBER_UDAY_R5_API=${api}`,
      `--dart-define=CYBER_UDAY_R5_AUTH_PORT=${authPort}`,`--dart-define=CYBER_UDAY_R5_PROJECT=${project}`,
      `--dart-define=CYBER_UDAY_R5_INCIDENT=${incident}`],'flutter-browser-build.log');
    let servedBuild=build;
    server=http.createServer((req,res)=>{
      const file=path.resolve(servedBuild,'.'+new URL(req.url,webOrigin).pathname);
      if(!file.startsWith(servedBuild+path.sep)&&file!==servedBuild){res.writeHead(403).end();return;}
      const target=file===servedBuild||file.endsWith(path.sep)?path.join(file,'index.html'):file;
      try {const bytes=fs.readFileSync(target);const ext=path.extname(target);
        res.setHeader('Content-Type',({'.html':'text/html','.js':'application/javascript','.wasm':'application/wasm','.json':'application/json'})[ext]||'application/octet-stream');res.end(bytes);
      } catch {res.writeHead(404).end();}
    });
    await new Promise(r=>server.listen(webPort,'127.0.0.1',r));
    const {chromium}=require('playwright');
    browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
    const errors=[],blocked=[],network=[];
    async function pageFor(role) {
      const context=await browser.newContext({viewport:{width:1280,height:1100}});
      await context.route('**/*',route=>{
        const url=new URL(route.request().url());
        if(url.hostname==='127.0.0.1'||url.hostname==='www.gstatic.com')return route.continue();
        blocked.push(url.origin);return route.abort();
      });
      const page=await context.newPage();page.on('pageerror',e=>errors.push(e.message));
      page.on('response',response=>{const u=new URL(response.url());network.push({origin:u.origin,path:u.pathname,status:response.status()});});
      await page.goto(webOrigin);await semantics(page);await signIn(page,role);return page;
    }
    async function semantics(page){const el=page.locator('flt-semantics-placeholder');await el.waitFor({state:'attached',timeout:120000});await el.evaluate(e=>e.click());}
    async function signIn(page,role){
      const email=page.getByRole('textbox',{name:'Synthetic email',exact:true});
      const password=page.getByRole('textbox',{name:'Synthetic password',exact:true});
      async function type(field,value){
        await field.click();await page.keyboard.press('ArrowRight');
        await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));
        await page.keyboard.press('ControlOrMeta+A');await page.keyboard.type(value,{delay:20});
      }
      await type(email,users[role].email);
      await page.getByText('Entered local identity: '+users[role].email,{exact:false}).waitFor();
      await type(password,users[role].password);
      await page.getByText('Entered password length: '+users[role].password.length,{exact:false}).waitFor();
      await page.getByRole('button',{name:'Sign in locally',exact:true}).click();
      try {await page.getByText('Emulator identity authenticated',{exact:true}).waitFor({timeout:30000});}
      catch {fs.writeFileSync(path.join(output,'browser-diagnostic.json'),JSON.stringify({errors,blocked,network:network.slice(-20),ui:await page.locator('body').ariaSnapshot()}));throw Error('Local browser sign-in failed; protected diagnostic records safe paths/status only.');}
    }
    async function click(page,label,message='Operation confirmed by local server'){
      await page.getByRole('button',{name:label,exact:true}).click();await page.getByText(message,{exact:false}).waitFor({timeout:30000});
    }
    const t=await pageFor('team');await click(t,'Create synthetic referral');
    await t.getByText('Server status: submitted',{exact:false}).waitFor();
    const r=await pageFor('reviewer');await click(r,'Reload server records');
    await click(r,'Check stale version','Request rejected: conflict');
    assert.equal((await fetch(api+'api/referrals')).status,401);
    assert.equal((await fetch(api+'api/referrals',{headers:{Authorization:'Bearer invalid-local-input'}})).status,401);
    await click(r,'Request information','Request rejected: conflict');
    await click(r,'Start review');await click(r,'Request information');
    await click(t,'Reload server records');await click(t,'Record response');
    await click(r,'Reload server records');
    for(const p of[t,r]){await p.getByText('Server status: responseRecorded',{exact:false}).waitFor();await p.getByText('Server history count: 4',{exact:false}).waitFor();}
    await t.reload();await semantics(t);await signIn(t,'team');await click(t,'Reload server records');
    await t.getByText('Server status: responseRecorded',{exact:false}).waitFor();
    for(const role of['citizen','outsider']){const p=await pageFor(role);await click(p,'Reload server records','Request rejected: forbidden');}
    const mutationCounts=sql("SELECT (SELECT count(*) FROM trusted_referral)::text||','||(SELECT count(*) FROM trusted_referral_activity)::text");
    sql(`UPDATE trusted_organization_membership SET state='SUSPENDED' WHERE principal_uid='${users.team.uid}'`);
    await click(t,'Reload server records','Request rejected: forbidden');
    sql(`UPDATE trusted_organization_membership SET state='REVOKED' WHERE principal_uid='${users.team.uid}'`);
    await click(t,'Reload server records','Request rejected: forbidden');
    sql(`UPDATE trusted_referral_grant SET state='REVOKED' WHERE actor_uid='${users.reviewer.uid}'`);
    await click(r,'Reload server records','Request rejected: forbidden');
    assert.equal(sql("SELECT (SELECT count(*) FROM trusted_referral)::text||','||(SELECT count(*) FROM trusted_referral_activity)::text"),mutationCounts);
    assert.equal(mutationCounts,'1,4');
    assert.ok(Number(sql("SELECT count(*) FROM trusted_api_authorization_audit_event WHERE decision='DENY'"))>=5);
    const audit=sql("SELECT json_agg(a)::text FROM trusted_api_authorization_audit_event a");
    for(const secret of secrets)assert.ok(!audit.includes(secret),'Audit must exclude tokens/passwords.');
    assert.ok(!/eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\./.test(audit),'Audit must exclude raw JWTs.');
    assert.deepEqual(errors,[]);
    assert.ok(!blocked.includes('https://identitytoolkit.googleapis.com'),'Production Auth origin must not be attempted.');
    const release=path.join(output,'release-canary');
    await logged(flutter,['--suppress-analytics','build','web','--release','--no-web-resources-cdn',
      '--target','test/support/referral_browser_harness.dart','--output',release,
      '--dart-define=CYBER_UDAY_R5_BROWSER=true',`--dart-define=CYBER_UDAY_R5_API=${api}`,
      `--dart-define=CYBER_UDAY_R5_AUTH_PORT=${authPort}`,`--dart-define=CYBER_UDAY_R5_PROJECT=${project}`], 'flutter-release-canary.log');
    servedBuild=release;
    const guard=await browser.newContext();let forbiddenRequests=0;
    await guard.route('**/*',route=>{const u=new URL(route.request().url());
      if(u.origin===api.slice(0,-1)||u.port===String(authPort))forbiddenRequests++;
      return u.origin===webOrigin?route.continue():route.abort();});
    const canary=await guard.newPage();await canary.goto(webOrigin);await semantics(canary);
    await canary.getByText('Integration unavailable',{exact:true}).waitFor();
    assert.equal(forbiddenRequests,0);
    return {result:'PASS',genuineEmulatorTokens:true,realFlutterBrowser:true,origins:{web:webOrigin,api},
      cors:'exact preflight allowed; foreign origin and header denied',workflow:'responseRecorded; four history events; refresh restored',
      membershipSuspensionAndRevocation:true,grantRevocation:true,unauthorizedMutation:false,referrals:1,activity:4,
      versionConflictRejected:true,releaseEmulatorEntryBlocked:true,pageErrors:0,blockedExternalOrigins:[...new Set(blocked)]};
  } finally {
    if(browser)await browser.close();
    if(server)await new Promise(r=>server.close(r));
    await stopBackend();delete env.FIREBASE_AUTH_EMULATOR_HOST;
    if(emulator.exitCode===null)await new Promise(resolve=>{const timer=setTimeout(()=>emulator.kill('SIGKILL'),10000);emulator.once('exit',()=>{clearTimeout(timer);resolve();});emulator.kill('SIGINT');});
  }
}
