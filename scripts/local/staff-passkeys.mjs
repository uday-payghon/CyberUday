// Local only. CDP virtual platform authenticator is NOT physical Touch ID.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import {spawn} from 'node:child_process';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);
export async function runPasskeys(c) {
  const {root,output,env,sql,startBackend,stopBackend,freePort,logged,flutter,secrets}=c;
  const project='demo-cyberuday-r7c',webPort=await freePort(),authPort=await freePort();
  const origin=`http://localhost:${webPort}`;
  const config=path.join(output,'firebase-passkeys.json');
  fs.writeFileSync(config,JSON.stringify({emulators:{auth:{host:'127.0.0.1',port:authPort},
    hub:{host:'127.0.0.1',port:await freePort()},logging:{host:'127.0.0.1',port:await freePort()},ui:{enabled:false},singleProjectMode:true}}));
  const emulator=spawn('/usr/local/bin/firebase',['emulators:start','--only','auth','--project',project,'--config',config],
    {cwd:output,env:{PATH:'/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin',HOME:output,CI:'true',FIREBASE_CLI_DISABLE_UPDATE_CHECK:'true'},stdio:'ignore'});
  let browser,server;
  const result={accounts:{},virtualAuthenticator:true,physicalTouchId:'MANUAL VERIFICATION REQUIRED',productionConnectivity:false};
  try {
    for(let i=0;i<120;i++){try{if((await fetch(`http://127.0.0.1:${authPort}/emulator/v1/projects/${project}/config`)).ok)break;}catch{}if(i===119||emulator.exitCode!==null)throw Error('Isolated emulator unavailable');await new Promise(r=>setTimeout(r,500));}
    const users={};
    for(const kind of ['analyst','lead','reviewer']){
      const password=crypto.randomBytes(32).toString('base64url');secrets.add(password);
      const email=`passkey.${kind}@cyberuday.test`;
      const r=await fetch(`http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator-only`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});assert.equal(r.status,200);
      const u=await r.json();secrets.add(u.idToken);secrets.add(u.refreshToken);users[kind]={email,password,uid:u.localId,token:u.idToken};
    }
    env.FIREBASE_AUTH_EMULATOR_HOST=`127.0.0.1:${authPort}`;
    const api=await startBackend('passkey-api.log',[
      '--spring.profiles.active=local,postgres-local,referrals-local,auth-emulator-local,passkeys-local',
      '--cyber-uday.trusted-api.local-test-auth.enabled=false','--cyber-uday.trusted-api.local-test-backend-identity.enabled=false',
      '--cyber-uday.trusted-api.firebase-id-token.enabled=true',`--cyber-uday.trusted-api.firebase-id-token.project-id=${project}`,
      `--cyber-uday.local-browser-origin=${origin}`]);
    assert.equal(sql("SELECT string_agg(version,',' ORDER BY installed_rank) FROM flyway_schema_history WHERE success"),'1,2,3,4,5');
    const incident=crypto.randomUUID(),team=crypto.randomUUID(),cell=crypto.randomUUID();
    sql(`INSERT INTO trusted_referral_incident VALUES ('${incident}','${team}','${cell}','PARTIAL','UNKNOWN','HIGH','{}');`);
    for(const kind of Object.keys(users)){const uid=users[kind].uid,type=kind==='reviewer'?'EXTERNAL_REVIEWER':'TEAM',org=kind==='reviewer'?cell:team;
      assert.match(uid,/^[A-Za-z0-9:_-]{1,128}$/);
      sql(`INSERT INTO trusted_principal VALUES ('${uid}','ACTIVE','${crypto.randomUUID()}',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP);
        INSERT INTO trusted_organization_membership(principal_uid,organization_id,operational_role,state,provenance) VALUES ('${uid}','${org}','${type}','ACTIVE','${crypto.randomUUID()}');
        INSERT INTO trusted_referral_grant(actor_uid,incident_id,organization_id,actor_type,state,provenance) VALUES ('${uid}','${incident}','${org}','${type}','ACTIVE','${crypto.randomUUID()}');`);
    }
    const call=async(endpoint,input,token,actualOrigin=origin)=>fetch(api+'api/local-passkeys/'+endpoint,{method:'POST',headers:{Origin:actualOrigin,'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},body:JSON.stringify(input)});
    assert.equal((await call('registration/options',{portal:'TEAM'})).status,401);
    assert.equal((await call('authentication/options',{portal:'TEAM'},null,'https://example.test')).status,403);
    const build=path.join(output,'passkey-web');
    const defines=['--dart-define=CYBER_UDAY_LOCAL_STAFF=true','--dart-define=CYBER_UDAY_LOCAL_PASSKEYS=true',
      `--dart-define=CYBER_UDAY_LOCAL_STAFF_API=${api}`,`--dart-define=CYBER_UDAY_LOCAL_STAFF_AUTH_PORT=${authPort}`,
      `--dart-define=CYBER_UDAY_LOCAL_STAFF_PROJECT=${project}`];
    await logged(flutter,['--suppress-analytics','build','web','--debug','--no-web-resources-cdn',
      '--target','lib/dev/local_staff/local_staff_main.dart','--output',build,...defines],'passkey-debug-build.log');
    let served=build;
    server=http.createServer((req,res)=>{const f=path.resolve(served,'.'+new URL(req.url,origin).pathname);
      if(!f.startsWith(served+path.sep)&&f!==served){res.writeHead(403).end();return;}
      const target=f===served||f.endsWith(path.sep)?path.join(f,'index.html'):f;
      try{const bytes=fs.readFileSync(target);res.setHeader('Cache-Control','no-store');res.setHeader('Content-Type',({'.html':'text/html','.js':'application/javascript','.wasm':'application/wasm','.json':'application/json','.png':'image/png','.woff2':'font/woff2'})[path.extname(target)]||'application/octet-stream');res.end(bytes);}catch{res.writeHead(404).end();}});
    await new Promise(r=>server.listen(webPort,'127.0.0.1',r));
    const {chromium}=require('playwright');
    browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
    const errors=[],external=[];
    async function pageAt(kind){const context=await browser.newContext({viewport:{width:1280,height:1100}});
      await context.route('**/*',r=>{const u=new URL(r.request().url());if(['localhost','127.0.0.1','www.gstatic.com'].includes(u.hostname))return r.continue();external.push(u.origin);return r.abort();});
      const p=await context.newPage();p.on('pageerror',e=>errors.push(e.message));
      let registration;
      p.on('request',q=>{if(q.url()===api+'api/local-passkeys/registration/finish')registration=q.postDataJSON();});
      const cdp=await context.newCDPSession(p);await cdp.send('WebAuthn.enable');
      const {authenticatorId}=await cdp.send('WebAuthn.addVirtualAuthenticator',{options:{protocol:'ctap2',transport:'internal',hasResidentKey:true,hasUserVerification:true,isUserVerified:true,automaticPresenceSimulation:true}});
      const route=kind==='reviewer'?'/login/cyber-cell':'/login/team';await p.goto(origin+'/#'+route);await semantics(p);
      return{p,cdp,authenticatorId,route,registration:()=>registration};}
    async function semantics(p){await p.waitForFunction(()=>document.querySelector('flt-semantics-placeholder')||document.querySelector('flt-semantics-host'),{},{timeout:120000});const h=p.locator('flt-semantics-placeholder');if(await h.count())await h.evaluate(e=>e.click());}
    async function passwordLogin(p,kind){for(const [field,value]of[['Email address',users[kind].email],['Password',users[kind].password]]){
      await p.getByRole('textbox',{name:field,exact:true}).click();await p.keyboard.press('ArrowRight');await p.waitForTimeout(100);await p.keyboard.press('ControlOrMeta+A');await p.keyboard.type(value,{delay:2});}
      await p.getByRole('button',{name:'Sign in',exact:true}).last().click();await workspace(p,kind);}
    async function workspace(p,kind){await p.getByText(kind==='reviewer'?'Local collaboration review':'Local Team operations',{exact:true}).waitFor({timeout:30000});await p.getByRole('button',{name:'Enroll local passkey',exact:true}).waitFor({timeout:30000});}
    async function signout(p){await p.getByRole('button',{name:'Sign out local account',exact:true}).click();await p.getByRole('textbox',{name:'Email address',exact:true}).waitFor();}
    async function signedResponse(p,portal,edit,uv=true){const r=await call('authentication/options',{portal});assert.equal(r.status,200);const options=await r.json();
      const response=await p.evaluate(async({options,uv})=>{const o=PublicKeyCredential.parseRequestOptionsFromJSON(options.publicKey);if(!uv)o.userVerification='discouraged';const c=await navigator.credentials.get({publicKey:o});return c.toJSON();},{options:options.options,uv});
      if(edit)edit(response);return{portal,requestId:options.requestId,response:JSON.stringify(response)};}
    const sessions={};
    for(const kind of Object.keys(users)){const session=await pageAt(kind);sessions[kind]=session;const{p}=session;
      await p.getByRole('button',{name:'Sign in with passkey',exact:true}).waitFor({timeout:30000});
      await passwordLogin(p,kind);await p.getByRole('button',{name:'Enroll local passkey',exact:true}).click();
      await p.waitForFunction(()=>document.querySelector('flt-semantics-host')?.textContent.includes('Confirmed by local backend'),{},{timeout:30000});
      for(let i=0;i<60&&sql(`SELECT count(*) FROM trusted_local_passkey WHERE principal_uid='${users[kind].uid}'`)!=='1';i++)await p.waitForTimeout(250);
      assert.equal(sql(`SELECT count(*) FROM trusted_local_passkey WHERE principal_uid='${users[kind].uid}'`),'1');
      assert.equal((await call('registration/finish',session.registration(),users[kind].token)).status,403);
      await signout(p);await p.getByRole('button',{name:'Sign in with passkey',exact:true}).click();await workspace(p,kind);
      await p.getByText(users[kind].email,{exact:true}).waitFor();
      await p.waitForTimeout(500);await p.screenshot({path:path.join(output,kind+'-passkey-workspace.png')});
      result.accounts[kind]={passwordEnrollment:true,passkeyLogin:true,uidPreserved:true};console.log(`Passkey browser: ${kind} enrollment and login PASS (virtual authenticator).`);
      await signout(p);
    }
    const{p,cdp,authenticatorId}=sessions.analyst;
    const good=await signedResponse(p,'TEAM');const first=await call('authentication/finish',good);assert.equal(first.status,200);
    const custom=await first.json();secrets.add(custom.customToken);
    const exchange=await fetch(`http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key=emulator-only`,{
      method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({token:custom.customToken,returnSecureToken:true})});
    assert.equal(exchange.status,200);const exchanged=await exchange.json();secrets.add(exchanged.idToken);secrets.add(exchanged.refreshToken);
    assert.equal(JSON.parse(Buffer.from(exchanged.idToken.split('.')[1],'base64url')).sub,users.analyst.uid);
    const access=await fetch(api+'api/referrals/session',{headers:{Authorization:'Bearer '+exchanged.idToken}});assert.equal(access.status,200);
    assert.equal((await access.json()).actorUid,users.analyst.uid);result.firebaseCustomTokenUidPreserved=true;
    assert.equal((await call('authentication/finish',good)).status,403);result.replayDenied=true;
    assert.equal((await call('authentication/finish',await signedResponse(p,'CELL'))).status,403);result.wrongPortalDenied=true;
    for(const [name,edit]of[
      ['signature',r=>{r.response.signature=Buffer.from('invalid-signature').toString('base64url');}],
      ['origin',r=>{const d=JSON.parse(Buffer.from(r.response.clientDataJSON,'base64url'));d.origin='https://example.test';r.response.clientDataJSON=Buffer.from(JSON.stringify(d)).toString('base64url');}],
      ['challenge',r=>{const d=JSON.parse(Buffer.from(r.response.clientDataJSON,'base64url'));d.challenge=crypto.randomBytes(32).toString('base64url');r.response.clientDataJSON=Buffer.from(JSON.stringify(d)).toString('base64url');}],
      ['rpHash',r=>{const a=Buffer.from(r.response.authenticatorData,'base64url');a[0]^=1;r.response.authenticatorData=a.toString('base64url');}],
    ]){assert.equal((await call('authentication/finish',await signedResponse(p,'TEAM',edit))).status,403);result[name+'Denied']=true;}
    await cdp.send('WebAuthn.setUserVerified',{authenticatorId,isUserVerified:false});
    assert.equal((await call('authentication/finish',await signedResponse(p,'TEAM',null,false))).status,403);result.missingUvDenied=true;
    await cdp.send('WebAuthn.setUserVerified',{authenticatorId,isUserVerified:true});
    const waiting=await signedResponse(p,'TEAM');sql(`UPDATE trusted_organization_membership SET state='REVOKED' WHERE principal_uid='${users.analyst.uid}'`);
    assert.equal((await call('authentication/finish',waiting)).status,403);result.revokedMembershipDenied=true;
    sql(`UPDATE trusted_organization_membership SET state='ACTIVE' WHERE principal_uid='${users.analyst.uid}'`);
    await passwordLogin(p,'analyst');await p.getByRole('button',{name:'Revoke local passkeys',exact:true}).click();
    for(let i=0;i<60&&sql(`SELECT count(*) FROM trusted_local_passkey WHERE principal_uid='${users.analyst.uid}' AND revoked`)!=='1';i++)await p.waitForTimeout(250);
    assert.equal(sql(`SELECT count(*) FROM trusted_local_passkey WHERE principal_uid='${users.analyst.uid}' AND revoked`),'1');await signout(p);
    assert.equal((await call('authentication/finish',await signedResponse(p,'TEAM'))).status,403);result.revokedCredentialDenied=true;
    await passwordLogin(p,'analyst');result.passwordRecovery=true;await signout(p);
    assert.equal(sql('SELECT count(*) FROM trusted_referral'),'0');
    const audit=sql('SELECT json_agg(a)::text FROM trusted_api_authorization_audit_event a');for(const secret of secrets)assert.ok(!audit.includes(secret));result.safeAudit=true;
    assert.deepEqual(errors,[]);assert.ok(external.every(x=>x==='https://accounts.google.com'));
    result.blockedOptionalSdkOrigins=[...new Set(external)];
    const release=path.join(output,'passkey-release-canary');await logged(flutter,['--suppress-analytics','build','web','--release','--no-web-resources-cdn','--target','lib/dev/local_staff/local_staff_main.dart','--output',release,...defines],'passkey-release.log');
    served=release;const rc=await browser.newContext(),rp=await rc.newPage();let contacts=0;
    await rc.route('**/*',r=>{const u=new URL(r.request().url());
      if(u.origin===api.slice(0,-1)||u.port===String(authPort)||u.hostname==='identitytoolkit.googleapis.com')contacts++;
      return u.origin===origin?r.continue():r.abort();});
    await rp.goto(origin);await semantics(rp);await rp.getByText('Integration unavailable',{exact:true}).waitFor();assert.equal(contacts,0);result.releaseFlagBlocked=true;
    const portalRelease=path.join(output,'portal-release-canary');
    await logged(flutter,['--suppress-analytics','build','web','--release','--no-web-resources-cdn','--target','test/support/legacy_admin_release_harness.dart','--output',portalRelease,...defines], 'portal-release.log');
    served=portalRelease;
    // A hash-only navigation would keep the previous canary's document alive.
    // New isolated pages must load the newly served release artifact instead.
    const pc=await browser.newContext();
    await pc.route('**/*',r=>new URL(r.request().url()).origin===origin?r.continue():r.abort());
    for(const route of ['/login/team','/login/cyber-cell']){
      const p=await pc.newPage();await p.goto(origin+'/#'+route);await semantics(p);
      for(let i=0;i<60 && !(await p.locator('body').ariaSnapshot()).includes('Operational access is unavailable.');i++)await p.waitForTimeout(250);
      assert.ok((await p.locator('body').ariaSnapshot()).includes('Operational access is unavailable.'));
      assert.equal(await p.getByRole('textbox').count(),0);assert.equal(await p.getByRole('button',{name:'Sign in with passkey',exact:true}).count(),0);
      await p.close();
    }
    result.releaseStaffFormsAbsent=true;
    result.result='PASS';fs.writeFileSync(path.join(output,'passkey-verification.json'),JSON.stringify(result,null,2));return result;
  }finally{if(browser)await browser.close();if(server)await new Promise(r=>server.close(r));await stopBackend();delete env.FIREBASE_AUTH_EMULATOR_HOST;if(emulator.exitCode===null)await new Promise(r=>{const t=setTimeout(()=>emulator.kill('SIGKILL'),10000);emulator.once('exit',()=>{clearTimeout(t);r();});emulator.kill('SIGINT');});}
}
