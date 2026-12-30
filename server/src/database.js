import {readFileSync} from 'node:fs';

export function databaseConfig(env) {
 const config={connectionString:env.DATABASE_URL,max:10,connectionTimeoutMillis:2500};
 if(!env.DATABASE_SSL_CA)return config;
 if(!env.DATABASE_URL)throw new Error('DATABASE_URL is required with DATABASE_SSL_CA');
 const url=new URL(env.DATABASE_URL);
 for(const key of ['sslmode','sslcert','sslkey','sslrootcert']) {
  if(url.searchParams.has(key))throw new Error('Remove SSL parameters from DATABASE_URL when using DATABASE_SSL_CA');
 }
 return {...config,ssl:{ca:readFileSync(env.DATABASE_SSL_CA,'utf8'),rejectUnauthorized:true}};
}
