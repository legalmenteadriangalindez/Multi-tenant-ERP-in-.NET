const {Client}=require('pg');
const assert=require('node:assert/strict'),fs=require('fs');
const cfg={host:process.env.PGHOST||'127.0.0.1',port:Number(process.env.PGPORT||5432),user:process.env.PGUSER||'postgres'};
async function connect(database,user=cfg.user){const c=new Client({...cfg,database,user});await c.connect();return c;}
const t1='11111111-1111-4111-8111-111111111111',t2='22222222-2222-4222-8222-222222222222';
const actor='aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',membership='bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const other='cccccccc-cccc-4ccc-8ccc-cccccccccccc';
let results=[];
async function test(name,fn){try{await fn();results.push({name,result:'PASS'});}catch(e){results.push({name,result:'FAIL',error:e.message});throw e;}}
async function denied(fn){try{await fn();assert.fail('Se esperaba denegación');}catch(e){if(e.code!=='42501')throw e;}}
async function main(){
 const admin=await connect('erp_shared_db');
 if((await admin.query('SELECT count(*)::int n FROM companies')).rows[0].n!==0) throw Error('Se requiere una base ERP vacía de datos operativos');
 await admin.query('CREATE ROLE test_erp_user LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS; GRANT erp_runtime TO test_erp_user; CREATE ROLE test_erp_admin LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS; GRANT erp_admin_runtime TO test_erp_admin');
 await admin.query('INSERT INTO authn.principals(login_name,actor_user_id,tenant_id,tenant_membership_id) VALUES ($1,$2,$3,$4),($5,$2,$3,$4)', ['test_erp_user',actor,t1,membership,'test_erp_admin']);
 await admin.query("INSERT INTO authn.permissions VALUES ('test_erp_user','pr_create_category'),('test_erp_admin','pr_create_company')");
 const companies=[];
 for(const [tenant,code] of [[t1,'A'],[t1,'B'],[t2,'C']]){
  const r=await admin.query("INSERT INTO companies(tenant_id,company_code,legal_name,company_type,country_code,default_currency_code,timezone,status) VALUES ($1,$2,$2,'company','CO','COP','UTC','active') RETURNING id",[tenant,code]);companies.push(Number(r.rows[0].id));
 }
 const branches=[];
 for(const company of [companies[0],companies[0],companies[1]]){
  const code='B'+branches.length;
  const r=await admin.query("INSERT INTO branches(tenant_id,company_id,branch_code,name,branch_type,status) VALUES ($1,$2,$3,$3,'office','active') RETURNING id",[t1,company,code]);branches.push(Number(r.rows[0].id));
 }
 const m=await admin.query("INSERT INTO company_memberships(tenant_id,company_id,tenant_membership_id,membership_status,valid_from) VALUES ($1,$2,$3,'active',now()-interval '1 day') RETURNING id",[t1,companies[0],membership]);
 await admin.query("INSERT INTO branch_assignments(tenant_id,company_id,company_membership_id,branch_id,valid_from,assignment_status) VALUES ($1,$2,$3,$4,now()-interval '1 day','active')",[t1,companies[0],m.rows[0].id,branches[0]]);
 const warehouses=[];
 for(const branch of branches.slice(0,2)){
  const code='W'+warehouses.length;
  const r=await admin.query("INSERT INTO warehouses(tenant_id,company_id,branch_id,warehouse_code,name,warehouse_type,status) VALUES ($1,$2,$3,$4,$4,'main','active') RETURNING id",[t1,companies[0],branch,code]);warehouses.push(Number(r.rows[0].id));
 }
 await admin.query("INSERT INTO warehouse_assignments(tenant_id,company_id,company_membership_id,warehouse_id,valid_from,assignment_status) VALUES ($1,$2,$3,$4,now()-interval '1 day','active')",[t1,companies[0],m.rows[0].id,warehouses[0]]);
 for(let i=0;i<warehouses.length;i++)await admin.query("INSERT INTO stock_movements(tenant_id,company_id,warehouse_id,movement_number,movement_type,occurred_at,status) VALUES ($1,$2,$3,$4,'entry',now(),'draft')",[t1,companies[0],warehouses[i],'M'+i]);
 const user=await connect('erp_shared_db','test_erp_user'), elevated=await connect('erp_shared_db','test_erp_admin');
 try{
  await test('Identidad LOGIN no privilegiada',async()=>{const r=await user.query("SELECT session_user, current_user,rolsuper,rolbypassrls FROM pg_roles WHERE rolname=session_user");assert.equal(r.rows[0].session_user,'test_erp_user');assert.equal(r.rows[0].rolsuper,false);assert.equal(r.rows[0].rolbypassrls,false);});
  await test('Empresa y sucursal autorizadas',async()=>{const r=await user.query('SELECT id FROM companies ORDER BY id');assert.deepEqual(r.rows.map(x=>Number(x.id)),[companies[0]]);const b=await user.query('SELECT id FROM branches ORDER BY id');assert.deepEqual(b.rows.map(x=>Number(x.id)),[branches[0]]);});
  await test('Movimientos limitados al almacén y sucursal asignados',async()=>{const r=await user.query('SELECT warehouse_id FROM stock_movements ORDER BY id');assert.deepEqual(r.rows.map(x=>Number(x.warehouse_id)),[warehouses[0]]);});
  await test('Suplantación mediante GUC no cambia el tenant',async()=>{await user.query("SELECT set_config('app.tenant_id',$1,false),set_config('app.actor_user_id',$2,false)",[t2,other]);const r=await user.query('SELECT tenant_id FROM companies');assert.deepEqual(r.rows.map(x=>x.tenant_id),[t1]);});
  await test('Denegación de contexto y actor falsos',async()=>{await denied(()=>user.query('SELECT public.assert_tenant_context($1)',[t2]));await denied(()=>user.query('SELECT authn.fn_assert_actor($1)',[other]));});
  await test('Sin escritura directa ni acceso a vínculos',async()=>{await denied(()=>user.query("UPDATE companies SET legal_name='x'"));await denied(()=>user.query('SELECT * FROM authn.principals'));});
  await test('Procedimiento autorizado y rechazo de permiso',async()=>{await user.query("CALL public.pr_create_category($1,'CAT','Categoría','general','active',NULL,NULL,$2,NULL)",[t1,actor]);await denied(()=>user.query("CALL public.pr_create_brand($1,'Marca','active','BR',NULL,NULL,$2,NULL)",[t1,actor]));});
  await test('Rol administrativo conserva límite de tenant',async()=>{const r=await elevated.query('SELECT id FROM companies ORDER BY id');assert.deepEqual(r.rows.map(x=>Number(x.id)),companies.slice(0,2));});
  await test('No se puede asumir propietario',async()=>{await denied(()=>user.query('SET ROLE erp_routine_owner'));});
 }finally{await user.end();await elevated.end();await admin.end();}
 const pa=await connect('platform_db');
 await pa.query("CREATE ROLE test_platform_user LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS; GRANT platform_runtime TO test_platform_user");
 await pa.query('INSERT INTO authn.principals(login_name,actor_user_id) VALUES ($1,$2)',['test_platform_user',actor]);
 const pu=await connect('platform_db','test_platform_user');
 try{
  await test('Plataforma bloquea lectura directa de datos privados',async()=>{await denied(()=>pu.query('SELECT * FROM public.users'));});
  await test('Plataforma rechaza actor y operación sin permiso',async()=>{await denied(()=>pu.query('SELECT authn.fn_assert_actor($1)',[other]));await denied(()=>pu.query("CALL public.pr_revoke_tenant_membership($1,$2)",[membership,actor]));});
 }finally{await pu.end();await pa.end();}
 const padmin=await connect('platform_db');
 const tenant=(await padmin.query("INSERT INTO tenants(tenant_code,name) VALUES ('TEST','Tenant de prueba') RETURNING id")).rows[0].id;
 const metric=(await padmin.query("INSERT INTO usage_metric_definitions(metric_code,name,unit_code) VALUES ('test','Prueba','unit') RETURNING id")).rows[0].id;
 await padmin.query("CREATE ROLE test_platform_worker LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS; GRANT platform_worker TO test_platform_worker");
 await padmin.query("INSERT INTO authn.principals(login_name,actor_user_id,tenant_id) VALUES ('test_platform_worker',$1,$2)",[actor,tenant]);
 await padmin.query("INSERT INTO authn.permissions VALUES ('test_platform_worker','pr_record_usage_event')");
 const w1=await connect('platform_db','test_platform_worker'),w2=await connect('platform_db','test_platform_worker');
 try{
  const call=(c,quantity)=>c.query("CALL public.pr_record_usage_event($1,$2,$3,'2026-01-01T00:00:00Z','test','key-1','{}'::jsonb,$4,NULL)",[tenant,metric,quantity,actor]);
  await test('Medición concurrente idempotente',async()=>{const [a,b]=await Promise.all([call(w1,3),call(w2,3)]);assert.equal(a.rows[0].p_event_id,b.rows[0].p_event_id);});
  await test('Conflicto de idempotencia rechazado',async()=>{try{await call(w1,4);assert.fail('Conflicto aceptado');}catch(e){assert.equal(e.code,'23505');}});
  await test('Un único evento persistido',async()=>{assert.equal((await padmin.query('SELECT count(*)::int n FROM usage_events')).rows[0].n,1);});
 }finally{await w1.end();await w2.end();await padmin.end();}
}
main().catch(e=>{console.error(e);process.exitCode=1}).finally(()=>{console.log(JSON.stringify(results,null,2));});

