# Security

- Never commit environment files or secrets.
- Supabase client must use only the public anon/publishable key.
- Service-role credentials must remain server-only and must not be exposed to browser bundles.
- Enforce authorization with database RLS and server-side checks, not UI visibility alone.
- Admin bootstrap should be performed for a verified account, using the reviewed SQL template and correct auth user UUID.
- Report security concerns privately to repository owner.