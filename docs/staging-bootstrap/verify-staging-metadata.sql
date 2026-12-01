-- Staging verification queries (READ ONLY).
-- Run only AFTER the owner executes the reviewed bootstrap in Lien Hoa HSK Staging.
-- These queries return metadata/counts only; they do not read learner content.
select count(*) as public_table_count
from information_schema.tables
where table_schema='public' and table_type='BASE TABLE';

select table_name, row_security
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relkind='r'
order by table_name;

select schemaname, tablename, policyname, permissive, roles, cmd
from pg_policies
where schemaname='public'
order by tablename, policyname;

select n.nspname as schema, p.proname, p.prosecdef as security_definer,
       p.proconfig as settings
from pg_proc p join pg_namespace n on n.oid=p.pronamespace
where n.nspname in ('public','private')
order by n.nspname,p.proname;

select extname, extversion
from pg_extension
where extname in ('pgcrypto','uuid-ossp')
order by extname;

select grantee, table_schema, table_name, privilege_type
from information_schema.table_privileges
where table_schema='public'
order by table_name, grantee, privilege_type;
