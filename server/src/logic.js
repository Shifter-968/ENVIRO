import { randomBytes, scrypt as scryptCb, timingSafeEqual, createHash } from 'node:crypto';
import { promisify } from 'node:util';
const scrypt=promisify(scryptCb);
export const hashToken=t=>createHash('sha256').update(t).digest('hex');
export const newToken=()=>randomBytes(32).toString('base64url');
export async function passwordHash(password){const salt=randomBytes(16).toString('hex');const hash=await scrypt(password,salt,64);return salt+':'+hash.toString('hex');}
export async function verifyPassword(password,stored){try{const [salt,hash]=stored.split(':');const expected=Buffer.from(hash,'hex');const actual=await scrypt(password,salt,64);return expected.length===actual.length&&timingSafeEqual(expected,actual)}catch{return false}}
export const categories=['Groceries','Food & dining','Auto services','Technology','Home & living','Health & beauty','Professional services','Other'];
export function fallbackIntent(raw){const text=raw.trim().slice(0,160);const openOnly=/\bopen\b|\bnow\b/i.test(text);const match=categories.find(c=>text.toLowerCase().includes(c.toLowerCase()));const query=text.replace(/\b(closest|nearest|near me|open now|open|show me|find me|find|please)\b/gi,' ').replace(/\s+/g,' ').trim();return {query:match?'':query,category:match||null,openOnly};}
export function validateIntent(input){if(!input||typeof input.query!=='string'||input.query.length>160||typeof input.openOnly!=='boolean'||!(input.category===null||categories.includes(input.category)))throw new Error('Invalid search intent');return {query:input.query,category:input.category,openOnly:input.openOnly};}
export function normalizeAreaName(value){return String(value||'').trim().toLowerCase().replace(/[^a-z0-9]+/g,'').slice(0,120)}
export function cookieToken(header=''){return header.split(';').map(x=>x.trim()).find(x=>x.startsWith('enviro_session='))?.slice('enviro_session='.length)||null}
