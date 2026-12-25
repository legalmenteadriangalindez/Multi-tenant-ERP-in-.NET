// Validación estática del paquete. Requiere Node.js y no modifica archivos.
const fs=require('fs'),path=require('path'),crypto=require('crypto');
const root=path.resolve(__dirname,'..'),errors=[],warnings=[];
const walk=d=>fs.readdirSync(d,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(d,e.name)):[path.join(d,e.name)]);
const files=walk(root),sql=files.filter(f=>/\.(sql|psql)$/i.test(f));
const rel=f=>path.relative(root,f).replace(/\\/g,'/');
const read=f=>fs.readFileSync(f,'utf8');
const refs=new Map(),hashes=new Map(),objects=new Map();
for(const f of sql){
 const s=read(f);
 if(!s.trim())errors.push('Archivo vacío '+rel(f));
 const hash=rel(f).split('/')[0]+':'+crypto.createHash('sha256').update(s).digest('hex');
 if(hashes.has(hash))warnings.push('Contenido repetido '+rel(f)+' / '+rel(hashes.get(hash)));else hashes.set(hash,f);
 if(f.endsWith('.psql'))for(const m of s.matchAll(/^\s*\\ir\s+([^\r\n]+)\s*$/gm)){
  const target=path.resolve(path.dirname(f),m[1].trim());
  if(!target.startsWith(root+path.sep)||!fs.existsSync(target))errors.push('Referencia inválida '+rel(f)+' '+m[1]);
  refs.set(target,(refs.get(target)||0)+1);
 }
 const db=rel(f).split('/')[0];
 for(const m of s.matchAll(/^CREATE\s+(?:OR\s+REPLACE\s+)?(TABLE|FUNCTION|PROCEDURE|(?:UNIQUE\s+)?INDEX|(?:CONSTRAINT\s+)?TRIGGER|VIEW)\s+((?:(?:public|authn)\.)?[a-z_][a-z0-9_]*)/gim)){
  if(!['platform_db','erp_shared_db'].includes(db))continue;
  const kind=m[1].toUpperCase(),qualified=m[2].toLowerCase(),name=qualified.split('.').pop();
  if(kind.includes('TRIGGER'))continue;
  const key=db+':'+kind+':'+(qualified.includes('.')?qualified:'public.'+qualified);
  if(objects.has(key))errors.push('Objeto repetido '+key+' '+rel(f));else objects.set(key,f);
  if(kind==='PROCEDURE'&&!name.startsWith('pr_'))warnings.push('Nombre de procedimiento '+name);
 }
 if(/\/01_tables\//.test(rel(f))){
  if(/^\s*(CREATE\s+(?:OR REPLACE\s+)?(?:FUNCTION|PROCEDURE|(?:UNIQUE\s+)?INDEX|(?:CONSTRAINT\s+)?TRIGGER)|GRANT|REVOKE|INSERT|ALTER\s+TABLE)\b/im.test(s))errors.push('Responsabilidad mezclada '+rel(f));
 }
 if(!rel(f).startsWith('tests/')&&/^\s*DROP\s+(DATABASE|SCHEMA|TABLE)\b/im.test(s))errors.push('Borrado destructivo '+rel(f));
}
for(const db of ['platform_db','erp_shared_db']){
 const tableFile=path.join(root,db,'01_schema/01_tables/001_tables.sql');
 const constraints=read(path.join(root,db,'01_schema/02_constraints/001_constraints.sql'));
 const tables=[...read(tableFile).matchAll(/^CREATE TABLE\s+(\w+)/gim)].map(m=>m[1]);
 for(const t of tables)if(!new RegExp('ALTER TABLE public\\.'+t+'\\s+ADD CONSTRAINT [^;]+PRIMARY KEY','i').test(constraints))errors.push('PK no encontrada '+db+'.'+t);
 if(db==='erp_shared_db'){
  const policy=read(path.join(root,db,'03_security/03_rls/001_policies.sql'));
  for(const t of tables)if(!policy.includes('CREATE POLICY tenant_scope ON public."'+t+'"'))errors.push('RLS ausente '+t);
 }
}
for(const [f,n] of refs)if(n>1&&f.endsWith('.sql'))warnings.push('Inclusión desde varios entrypoints '+rel(f));
console.log(JSON.stringify({status:errors.length?'ERROR':'CORRECTO',files:files.length,sql:sql.length,objects:objects.size,errors,warnings,pending:['Aprobación funcional y pruebas de carga'],not_run:['PostgreSQL desde este validador']},null,2));
if(errors.length)process.exitCode=1;
