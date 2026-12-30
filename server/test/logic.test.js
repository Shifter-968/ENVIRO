import test from 'node:test';
import assert from 'node:assert/strict';
import {passwordHash,verifyPassword,hashToken,newToken,fallbackIntent,validateIntent,cookieToken,normalizeAreaName} from '../src/logic.js';
test('hashes and validates passwords',async()=>{const hash=await passwordHash('my-long-demo-password');assert.equal(await verifyPassword('my-long-demo-password',hash),true);assert.equal(await verifyPassword('incorrect-password',hash),false);assert.notEqual(hash,await passwordHash('my-long-demo-password'))});
test('opaque session tokens',()=>{assert.notEqual(newToken(),newToken());assert.equal(hashToken('x').length,64);assert.equal(cookieToken('foo=a; enviro_session=abc'),'abc')});
test('fallback search intent',()=>{assert.deepEqual(fallbackIntent('Find groceries open now near me'),{query:'',category:'Groceries',openOnly:true});assert.equal(fallbackIntent('nearest barber').query,'barber')});
test('rejects invalid AI output',()=>{assert.throws(()=>validateIntent({query:'x',openOnly:true,category:'not real'}));assert.deepEqual(validateIntent({query:'barber',openOnly:true,category:null}),{query:'barber',openOnly:true,category:null})});
test('normalizes approved area names safely',()=>{assert.equal(normalizeAreaName('  Mbabane!  '),'mbabane');assert.equal(normalizeAreaName('Manzini --  Central'),'manzinicentral');assert.equal(normalizeAreaName(null),'')});
