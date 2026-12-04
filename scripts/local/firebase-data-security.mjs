// REST clients of local emulators; no production Firebase config/credentials.
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
const project='demo-cyberuday-r6a';
const auth='http://127.0.0.1:19099';
const db=`http://127.0.0.1:18080/v1/projects/${project}/databases/(default)/documents`;
const storage=`http://127.0.0.1:19199/v0/b/${project}.appspot.com/o`;
if(process.argv.slice(2).join(' ')!=='--run-local'){console.log('Requires explicit local emulator setup and --run-local.');process.exit(0);}
let tests=0;
const headers=token=>token?{Authorization:`Bearer ${token}`} : {};
async function denied(response,malformed=false){
 if(response.status===400&&malformed){const body=await response.json();assert.equal(body.error?.status,'INVALID_ARGUMENT');}
 else assert.ok([401,403].includes(response.status),`Expected denial, received ${response.status}`);
 tests++;
}
async function signup(label){
 const password=crypto.randomBytes(32).toString('hex'),email=`${label}-${crypto.randomUUID()}@example.test`;
 const response=await fetch(`${auth}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator-only`,{
  method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password,returnSecureToken:true})});
 assert.equal(response.status,200);return {email,password,...await response.json()};
}
const alice=await signup('citizen-a'),bob=await signup('citizen-b'),elevated=await signup('forged-role');
const claims=await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:update`,{
 method:'POST',headers:{Authorization:'Bearer owner','Content-Type':'application/json'},
 body:JSON.stringify({localId:elevated.localId,customAttributes:JSON.stringify({admin:true,staff:true,role:'ADMIN'})})});
assert.equal(claims.status,200);
const signed=await fetch(`${auth}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=emulator-only`,{
 method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email:elevated.email,password:elevated.password,returnSecureToken:true})});
assert.equal(signed.status,200);elevated.idToken=(await signed.json()).idToken;
const payload=JSON.parse(Buffer.from(elevated.idToken.split('.')[1],'base64url'));
assert.equal(payload.admin,true);assert.equal(payload.staff,true);tests++;
const identities=[null,alice.idToken,bob.idToken,elevated.idToken,'local-test-staff-token','local-test-reviewer-token'];
for(const collection of ['reports','threats','emergency_actions','cyber_news','bank_connections','users','unknown','admin','team','cyber_cell']){
 const record=collection==='users'||collection==='bank_connections'?alice.localId:'synthetic-record';
 const document=`${db}/${collection}/${record}`;
 const seed=await fetch(document,{method:'PATCH',headers:{...headers('owner'),'Content-Type':'application/json'},
  body:JSON.stringify({fields:{userId:{stringValue:alice.localId},status:{stringValue:collection==='cyber_news'?'Published':'Pending'},role:{stringValue:'ADMIN'}}})});
 assert.equal(seed.status,200);tests++;
 const positive=await fetch(document,{headers:headers('owner')});assert.equal(positive.status,200);tests++;
 for(const identity of identities){
  const malformed=identity?.startsWith('local-test-')??false;
  await denied(await fetch(document,{headers:headers(identity)}),malformed);
  await denied(await fetch(`${db}/${collection}`,{headers:headers(identity)}),malformed);
  await denied(await fetch(document,{method:'PATCH',headers:{...headers(identity),'Content-Type':'application/json'},body:JSON.stringify({fields:{userId:{stringValue:alice.localId},role:{stringValue:'ADMIN'}}})}),malformed);
  await denied(await fetch(document,{method:'DELETE',headers:headers(identity)}),malformed);
 }
 await denied(await fetch(`${document}/private/child`,{headers:headers(alice.idToken)}));
}
const query=await fetch(`${db}:runQuery`,{method:'POST',headers:{...headers(alice.idToken),'Content-Type':'application/json'},
 body:JSON.stringify({structuredQuery:{from:[{collectionId:'reports'}],where:{fieldFilter:{field:{fieldPath:'userId'},op:'EQUAL',value:{stringValue:alice.localId}}}}})});
await denied(query);
const object='synthetic.txt';
const upload=await fetch(`${storage}?name=${object}`,{method:'POST',headers:{...headers('owner'),'Content-Type':'text/plain'},body:'Harmless local fixture'});
assert.equal(upload.status,200);tests++;
assert.equal((await fetch(`${storage}/${object}`,{headers:headers('owner')})).status,200);tests++;
// CLI 15.8 Storage runtime crashes parsing non-JWT fixture strings. Do not
// misreport that crash as successful rules enforcement; record the limitation.
for(const identity of identities.slice(0,4)){
 await denied(await fetch(`${storage}/${object}`,{headers:headers(identity)}));
 await denied(await fetch(`${storage}/${object}?alt=media`,{headers:headers(identity)}));
 await denied(await fetch(storage,{headers:headers(identity)}));
 await denied(await fetch(`${storage}?name=unapproved.txt`,{method:'POST',headers:{...headers(identity),'Content-Type':'text/plain'},body:'Harmless'}));
 await denied(await fetch(`${storage}/${object}`,{method:'DELETE',headers:headers(identity)}));
}
console.log(JSON.stringify({result:'PASS',assertions:tests,project,emulatedOnly:true,
 sourceRules:'Separate local deny-all candidates',identities:'anonymous, two citizens, emulator-issued admin/staff claims, static Team/Cell fixtures',
 storageMalformedFixtureTokens:'UNVERIFIED: CLI 15.8 runtime crashes on non-JWT fixture strings',
 privilegedOwnerBypassUsedOnlyForSyntheticSetup:true,requiredCloudOperations:'Blocked pending approved schema/ownership/workflow',productionVerified:false},null,2));
