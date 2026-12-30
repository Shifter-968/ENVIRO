import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtempSync,writeFileSync,unlinkSync,rmdirSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {rootCertificates} from 'node:tls';
import {databaseConfig} from '../src/database.js';

test('configures verified TLS with the supplied database CA',()=>{
 const dir=mkdtempSync(join(tmpdir(),'enviro-ca-'));
 const path=join(dir,'ca.crt');
 try {
  writeFileSync(path,rootCertificates[0]);
  const config=databaseConfig({DATABASE_URL:'postgresql://localhost/enviro',DATABASE_SSL_CA:path});
  assert.equal(config.ssl.ca,rootCertificates[0]);
  assert.equal(config.ssl.rejectUnauthorized,true);
 } finally {
  unlinkSync(path);
  rmdirSync(dir);
 }
});

test('rejects conflicting URL SSL options and missing TLS configuration',()=>{
 assert.throws(()=>databaseConfig({DATABASE_SSL_CA:'ca.crt'}),/DATABASE_URL is required/);
 assert.throws(()=>databaseConfig({DATABASE_URL:'postgresql://localhost/enviro?sslmode=disable',DATABASE_SSL_CA:'ca.crt'}),/Remove SSL parameters/);
});
