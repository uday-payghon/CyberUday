// Explicit local-only citizen browser acceptance; no backend or production credentials.
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
import {spawn,execFileSync} from 'node:child_process';
import {createRequire} from 'node:module';
const require=createRequire(import.meta.url);
const python=process.env.CYBER_UDAY_TEST_PYTHON ?? 'python3';
if(process.argv[2]!=='--run-local'){console.log('Use --run-local for an isolated Auth-emulator browser check.');process.exit(0);}
const root=process.cwd();
assert(fs.existsSync(path.join(root,'lib/main.dart')),'Run from the existing project root');
const out=fs.mkdtempSync('/private/tmp/cyber-uday-p2-browser-');fs.chmodSync(out,0o700);
const report={localOnly:true,output:out,checks:[],errors:[],failedRequests:[],blockedRequests:[]};
const wait=ms=>new Promise(r=>setTimeout(r,ms));
async function freePort(){const s=http.createServer();await new Promise(r=>s.listen(0,'127.0.0.1',r));const p=s.address().port;await new Promise(r=>s.close(r));return p;}
const authPort=await freePort(),hubPort=await freePort(),logPort=await freePort();
const config=path.join(out,'firebase.json');
fs.writeFileSync(config,JSON.stringify({emulators:{auth:{host:'127.0.0.1',port:authPort},hub:{host:'127.0.0.1',port:hubPort},logging:{host:'127.0.0.1',port:logPort},ui:{enabled:false},singleProjectMode:true}}));
const env={...process.env,HOME:out,CI:'true',FIREBASE_CLI_DISABLE_UPDATE_CHECK:'true'};
const emulator=spawn('/usr/local/bin/firebase',['emulators:start','--only','auth','--project','demo-cyberuday-p2','--config',config],{cwd:out,env,stdio:'ignore'});
let browser,server,page;
try{
 let ready=false;
 for(let i=0;i<90;i++){if(emulator.exitCode!==null)throw Error('Auth emulator exited before readiness');try{if((await fetch(`http://127.0.0.1:${authPort}/emulator/v1/projects/demo-cyberuday-p2/config`)).ok){ready=true;break;}}catch{}await wait(500);}
 assert(ready,'Local Auth emulator unavailable; no production fallback');
 const email=`citizen-${crypto.randomUUID()}@example.test`,password=crypto.randomBytes(24).toString('hex');
 const signup=await fetch(`http://127.0.0.1:${authPort}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator-only`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:false})});
 assert.equal(signup.status,200);const syntheticUid=(await signup.json()).localId;report.checks.push('Fresh nonprivileged synthetic citizen created only in Auth emulator');
 const build=path.join(out,'web');
 const log=fs.openSync(path.join(out,'flutter-build.log'),'w');
 const flutter=process.env.CYBER_UDAY_R3_FLUTTER ?? 'flutter';
 const buildProcess=spawn(flutter,['build','web','--debug','--no-web-resources-cdn','--target=test/support/citizen_report_auth_harness.dart',`--output=${build}`,'--dart-define=CYBER_UDAY_CITIZEN_CLOUD_DISABLED=true','--dart-define=CYBER_UDAY_P2_AUTH_TEST=true',`--dart-define=CYBER_UDAY_P2_AUTH_PORT=${authPort}`],{cwd:root,stdio:['ignore',log,log]});
 const exit=await new Promise(r=>buildProcess.once('exit',r));fs.closeSync(log);assert.equal(exit,0,'Local authenticated browser build failed; see build log');
 let servedBuild=build;
 server=http.createServer((req,res)=>{let f=path.resolve(servedBuild,'.'+new URL(req.url,'http://localhost').pathname);if(!f.startsWith(servedBuild+path.sep)||!fs.existsSync(f)||fs.statSync(f).isDirectory())f=path.join(servedBuild,'index.html');res.setHeader('Content-Type',({'.html':'text/html','.js':'application/javascript','.wasm':'application/wasm','.json':'application/json','.ttf':'font/ttf'})[path.extname(f)]||'application/octet-stream');fs.createReadStream(f).pipe(res);});
 await new Promise(r=>server.listen(0,'127.0.0.1',r));const origin='http://127.0.0.1:'+server.address().port;
 const {chromium}=require('playwright');
 browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'});
 const c=await browser.newContext({viewport:{width:1440,height:1100},acceptDownloads:true}),p=await c.newPage();
 page=p;
 p.setDefaultTimeout(12000);
 await c.route('**/*',r=>{const u=new URL(r.request().url());if(['127.0.0.1','www.gstatic.com','fonts.gstatic.com','accounts.google.com'].includes(u.hostname)||['blob:','data:'].includes(u.protocol))return r.continue();report.blockedRequests.push({host:u.hostname});return r.abort();});
 p.on('pageerror',e=>report.errors.push({category:e.name}));p.on('requestfailed',r=>report.failedRequests.push({host:new URL(r.url()).hostname,failure:r.failure()?.errorText}));
 async function semantics(){await p.waitForFunction(()=>document.querySelector('flt-semantics-placeholder')||document.querySelector('flt-semantics-host'));if(await p.locator('flt-semantics-placeholder').count())await p.locator('flt-semantics-placeholder').evaluate(e=>e.click());}
 async function contains(s){for(let i=0;i<100;i++){if((await p.locator('body').ariaSnapshot()).includes(s))return;await wait(100);}throw Error('Expected UI content unavailable: '+s);}
 async function click(name,first=false){let f=p.getByRole('button',{name,exact:true});f=first?f.first():f.last();for(let i=0;i<20;i++){if(await f.count()){const b=await f.boundingBox();if(b&&b.y>=65&&b.y+b.height<p.viewportSize().height){await f.click();await wait(240);return;}if(b&&b.y<65){await p.mouse.move(p.viewportSize().width-90,300);await p.mouse.wheel(0,-500);await wait(140);continue;}}await p.mouse.move(p.viewportSize().width-90,500);await p.mouse.wheel(0,500);await wait(140);}throw Error('Button not reachable: '+name);}
 async function nav(name){if(p.viewportSize().width<900){await p.getByRole('button',{name:'Open navigation menu',exact:true}).click();await wait(350);}const f=p.getByRole('button',{name:new RegExp('^'+name)}).first();await f.click();await wait(450);}
 async function shot(name){await p.screenshot({path:path.join(out,name+'.png')});}
 async function input(label,text){const f=p.getByRole('textbox',{name:label,exact:true});let reached=false;
  for(let i=0;i<20;i++){if(await f.count()){const box=await f.boundingBox();if(box&&box.y>=65&&box.y+box.height<p.viewportSize().height){await f.click();reached=true;break;}if(box&&box.y<65){await p.mouse.move(p.viewportSize().width-8,300);await p.mouse.wheel(0,-400);await wait(150);continue;}}
   await p.mouse.move(p.viewportSize().width-8,400);await p.mouse.wheel(0,400);await wait(150);}
  assert(reached,'Field must be visibly reachable: '+label);await p.keyboard.press('ArrowRight');await wait(150);await p.keyboard.press('Meta+A');await p.keyboard.insertText(text);}
 async function attach(file){const pending=p.waitForEvent('filechooser');await click('Attach local evidence');const chooser=await pending;await chooser.setFiles(file);await wait(350);}
 async function pdf(name,expected){const pending=p.waitForEvent('download');await click('Generate PDF report');const d=await pending;const f=path.join(out,name+'.pdf');await d.saveAs(f);execFileSync(python,['-c','from pypdf import PdfReader; import sys; t="\\n".join(p.extract_text() for p in PdfReader(sys.argv[1]).pages); assert "LOCAL DRAFT - NOT SUBMITTED" in t; assert "Risk classification:" in t; assert "SHA-256" in t; assert sys.argv[2] in t',f,expected]);}
 async function legacyPdf(name,expected){const pending=p.waitForEvent('download');await click('Generate PDF report');const d=await pending;const f=path.join(out,name+'.pdf');await d.saveAs(f);execFileSync(python,['-c','from pypdf import PdfReader; import sys; t="\\n".join(p.extract_text() for p in PdfReader(sys.argv[1]).pages); assert "LOCAL DRAFT - NOT SUBMITTED" in t; assert sys.argv[2] in t',f,expected]);}
 async function evidence(index,name,source){const button=p.getByRole('button',{name:'Download evidence file',exact:true}).nth(index);await button.scrollIntoViewIfNeeded();const pending=p.waitForEvent('download');await button.click();const d=await pending;assert.equal(d.suggestedFilename(),path.basename(source).replace(/[^A-Za-z0-9._-]/g,'_'));const target=path.join(out,name);await d.saveAs(target);const bytes=fs.readFileSync(target),original=fs.readFileSync(source),hash=buffer=>crypto.createHash('sha256').update(buffer).digest('hex');assert.deepEqual(bytes,original);assert.equal(hash(bytes),hash(original));(report.evidenceHashes ??= {})[name]=hash(bytes);}
 await p.goto(origin);await semantics();await input('Email address',email);await input('Password',password);await click('Sign in');await contains('Your protection overview');
 report.checks.push('Real Firebase SDK email/password sign-in against loopback Auth emulator reaches citizen Home');
 const note=path.join(out,'harmless-note.txt');fs.writeFileSync(note,'Harmless local evidence. No personal data.');
 const png=path.join(out,'harmless-image.png');execFileSync(python,['-c','from PIL import Image; import sys; Image.new("RGB",(64,32),(15,118,110)).save(sys.argv[1])',png]);
 const attachmentPdf=path.join(out,'harmless + attachment.pdf');execFileSync(python,['-c','from pypdf import PdfWriter; import sys; p=PdfWriter(); p.add_blank_page(200,200); p.write(sys.argv[1])',attachmentPdf]);
 const legacyKey='flutter.cyber_uday.local_reports.v1.'+crypto.createHash('sha256').update(syntheticUid).digest('hex');
 const legacyDraft={id:crypto.randomBytes(16).toString('base64url'),description:'Legacy synthetic recovered incident',timeline:'Synthetic legacy timeline',notes:'No personal data',updatedAt:new Date().toISOString(),scan:null,attachments:[]};
 const legacyRaw=JSON.stringify(JSON.stringify([null,legacyDraft]));await p.evaluate(({key,value})=>localStorage.setItem(key,value),{key:legacyKey,value:legacyRaw});
 await nav('Threat Scanner');await contains('Check safely');await p.mouse.move(1350,300);await p.mouse.wheel(0,1300);await wait(200);
 const checkBox=await p.getByRole('button',{name:'Check safely',exact:true}).last().boundingBox();assert(checkBox,'Visible Check safely control required');await p.mouse.click(checkBox.x+45,checkBox.y-35);await p.keyboard.press('ArrowRight');await p.keyboard.press('Meta+A');await p.keyboard.type('https://example.com/',{delay:5});await click('Check safely');await click('Create report from this scan');await contains('Original scan findings and limitations');await shot('desktop-imported-scan');
 await p.getByText('Original scan findings and limitations',{exact:true}).click();await input('Describe the attack or fraud','Day 2B desktop synthetic incident');await attach(png);await attach(note);await contains('harmless-image.png');await contains('harmless-note.txt');
 let consentSelected=false;for(let i=0;i<20;i++){const consent=p.getByRole('checkbox',{name:'I understand this draft stays only in the open app session and is not encrypted or backed up.',exact:true});if(await consent.count()){const box=await consent.boundingBox();if(box&&box.y>65&&box.y+box.height<p.viewportSize().height){await consent.click();consentSelected=true;break;}}await p.mouse.move(p.viewportSize().width-90,500);await p.mouse.wheel(0,450);await wait(150);}assert(consentSelected,'Visible consent checkbox required');await click('Keep draft for this session');await contains('Kept for this open session only. Not submitted or backed up.');
 await evidence(0,'downloaded-image.png',png);await evidence(1,'downloaded-note.txt',note);await click('Remove attachment');await attach(attachmentPdf);await contains('harmless + attachment.pdf');await evidence(1,'downloaded-attachment.pdf',attachmentPdf);await pdf('desktop-local-report','Day 2B desktop synthetic incident');await shot('desktop-report');report.checks.push('Desktop: scan-to-report, PNG/TXT/PDF downloads, exact bytes and SHA-256, sanitized names and labeled report PDF');
 await p.reload();await semantics();await contains('Welcome back');await input('Email address',email);await input('Password',password);await click('Sign in');await contains('Your protection overview');await nav('Report Crime');await contains('No drafts in this open session.');report.checks.push('Session-only draft disappeared after refresh and explicit emulator reauthentication');
 await contains('Refreshing or closing the page may permanently erase them');await contains('Online report submission is not available');await contains('Cloud report history is not available');
 const recoveryDialog=p.getByRole('alertdialog');
 await click('Find older drafts');await recoveryDialog.getByRole('button',{name:'Cancel',exact:true}).click();await recoveryDialog.waitFor({state:'hidden'});assert(!(await p.locator('body').ariaSnapshot()).includes(legacyDraft.description));
 await click('Find older drafts');await recoveryDialog.getByRole('button',{name:'Find older drafts',exact:true}).click();await recoveryDialog.waitFor({state:'hidden'});await contains(legacyDraft.description);await contains('The original browser data was left unchanged');
 await p.getByRole('button',{name:'Open saved draft',exact:true}).last().click();await contains('Local draft reopened.');await input('Describe the attack or fraud','Edited synthetic legacy incident');await legacyPdf('legacy-recovered-report','Edited synthetic legacy incident');assert.equal(await p.evaluate(key=>localStorage.getItem(key),legacyKey),legacyRaw);report.checks.push('Legacy: cancel hides record; consent recovers valid row alongside malformed row; edit and PDF export leave original bytes unchanged');
 await p.setViewportSize({width:390,height:844});await nav('Threat Scanner');await contains('Check safely');await p.mouse.move(350,300);await p.mouse.wheel(0,1300);await wait(200);const mobileCheck=await p.getByRole('button',{name:'Check safely',exact:true}).last().boundingBox();assert(mobileCheck,'Visible mobile Check safely control required');await p.mouse.click(mobileCheck.x+30,mobileCheck.y-35);await p.keyboard.press('ArrowRight');await p.keyboard.press('Meta+A');await p.keyboard.type('Harmless mobile local report.',{delay:5});await click('Check safely');await click('Create report from this scan');await contains('Original scan findings and limitations');await p.getByText('Original scan findings and limitations',{exact:true}).click();await input('Describe the attack or fraud','Day 2B mobile synthetic incident');await attach(png);await contains('harmless-image.png');await shot('mobile-report');report.checks.push('Mobile: scanner-to-report layout, synthetic attachment, and session-only disclosure verified');
 await p.setViewportSize({width:1440,height:1100});await p.mouse.move(1200,200);await p.mouse.wheel(0,-4000);await wait(350);
 await input('Describe the attack or fraud','नमस्ते सुरक्षित स्थानीय मसौदा');await click('Generate PDF report');await contains('PDF export currently supports basic Latin text only.');await shot('unicode-export-rejected');
 report.checks.push('Unicode PDF unsupported: clear failure, local form retained; no fake export success');
 await p.getByRole('button',{name:/Profile/}).click();await p.getByRole('menuitem',{name:'Sign out',exact:true}).click();await click('Sign out');await contains('Welcome back');await p.reload();await semantics();await contains('Welcome back');
 report.checks.push('Actual emulator citizen logout and refresh block Home');
 assert.equal(report.errors.length,0);assert.equal(report.failedRequests.length,0);assert.equal(report.blockedRequests.length,0);
 if(process.env.CYBER_UDAY_RELEASE_WEB){
  servedBuild=path.resolve(process.env.CYBER_UDAY_RELEASE_WEB);
  assert(fs.existsSync(path.join(servedBuild,'main.dart.js')),'Release build missing');
  const release=await browser.newContext({serviceWorkers:'block'});
  await release.route('**/*',r=>[origin,'https://www.gstatic.com','https://fonts.gstatic.com'].includes(new URL(r.request().url()).origin)?r.continue():r.abort());
  for(const route of ['/admin','/team/demo','/cyber-cell/demo','/team/local','/cyber-cell/local']){
   const releasePage=await release.newPage();
   await releasePage.goto(origin+'/#'+route);
   await releasePage.locator('flt-semantics-placeholder').evaluate(e=>e.click());
   let snapshot;
   for(let i=0;i<50;i++){
    snapshot=await releasePage.locator('body').ariaSnapshot();
    if(snapshot.includes('Operational access is unavailable'))break;
    await wait(100);
   }
   assert(snapshot.includes('Operational access is unavailable'),route);
   assert(!/Continue with Demo|Login as Demo|Sign in with passkey|textbox "Password"/i.test(snapshot),route);
   await releasePage.close();
  }
  await release.close();
  report.checks.push('Normal JS release: Admin and direct Team/Cell demo and local routes remain restricted');
 }
 report.status='PASS';
}catch(e){report.status='FAIL';report.failure=e.message;process.exitCode=1;
 if(page&&!page.isClosed()){const login=await page.getByText('Welcome back',{exact:true}).count();await page.screenshot({path:path.join(out,'failure.png'),mask:login?[page.locator('input,textarea')]:[]}).catch(()=>{});
 if(!login)fs.writeFileSync(path.join(out,'failure-ui.txt'),(await page.locator('body').ariaSnapshot()).split('\n').filter(s=>!s.includes('Profile')).join('\n'));}}
finally{
 if(browser)await browser.close();if(server)await new Promise(r=>server.close(r));
 if(emulator.exitCode===null)await new Promise(r=>{const t=setTimeout(()=>emulator.kill('SIGKILL'),8000);emulator.once('exit',()=>{clearTimeout(t);r();});emulator.kill('SIGINT');});
 fs.rmSync(path.join(out,'firebase-debug.log'),{force:true});
 report.cleanup='Task-owned Auth emulator, browser and HTTP server stopped; synthetic-only evidence retained';
 report.authLimitation='Local harness uses the existing fresh named-app/Persistence.NONE emulator pattern and explicitly signs in again after reload. Production Auth persistence was not tested; no production fallback is allowed.';
 fs.writeFileSync(path.join(out,'RESULT.json'),JSON.stringify(report,null,2));console.log(JSON.stringify(report,null,2));
}
