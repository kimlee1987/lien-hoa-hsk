-- M31.4.12 read-only table-by-table privilege inventory. Execute only SELECT queries.
WITH public_tables AS (
 SELECT c.relname,c.relrowsecurity,c.relforcerowsecurity
 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
 WHERE n.nspname='public' AND c.relkind='r'
), grants AS (
 SELECT table_name,grantee,string_agg(DISTINCT privilege_type,', ' ORDER BY privilege_type) privileges
 FROM information_schema.table_privileges
 WHERE table_schema='public' AND grantee IN ('anon','authenticated','service_role')
 GROUP BY table_name,grantee
), policies AS (
 SELECT tablename,string_agg(policyname,', ' ORDER BY policyname) policy_names
 FROM pg_policies WHERE schemaname='public' GROUP BY tablename
)
SELECT t.relname table_name,t.relrowsecurity rls_enabled,t.relforcerowsecurity force_rls,
 g1.privileges anon_grants,g2.privileges authenticated_grants,g3.privileges service_role_grants,
 p.policy_names
FROM public_tables t
LEFT JOIN grants g1 ON g1.table_name=t.relname AND g1.grantee='anon'
LEFT JOIN grants g2 ON g2.table_name=t.relname AND g2.grantee='authenticated'
LEFT JOIN grants g3 ON g3.table_name=t.relname AND g3.grantee='service_role'
LEFT JOIN policies p ON p.tablename=t.relname
ORDER BY t.relname;
