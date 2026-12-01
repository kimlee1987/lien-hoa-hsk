-- Fully disposable M31.4.20 trigger/function regression fixture. Synthetic data only.
CREATE ROLE anon;
CREATE ROLE authenticated;
CREATE ROLE service_role;
CREATE SCHEMA auth;
CREATE SCHEMA private;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULLIF(current_setting('request.jwt.claim.sub',true),'')::uuid $$;
CREATE TABLE public.subscription_events(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), subscription_id uuid, user_id uuid, actor_id uuid,
 event_type text, details jsonb, created_at timestamptz DEFAULT now());
CREATE TABLE public.user_subscriptions(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, plan_code text, status text,
 starts_at timestamptz, ends_at timestamptz, provider text, provider_reference text,
 created_at timestamptz DEFAULT now(), activated_by uuid, activation_note text);
CREATE TABLE public.vocabulary(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), is_published boolean NOT NULL DEFAULT false,
 review_status text, source_verified boolean, hanzi text, pinyin text, meaning_vi text);
CREATE FUNCTION private.audit_subscription_change() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='pg_catalog','public'
 AS $$ BEGIN INSERT INTO public.subscription_events(subscription_id,user_id,actor_id,event_type,details)
 VALUES(coalesce(new.id,old.id),coalesce(new.user_id,old.user_id),auth.uid(),
 CASE WHEN tg_op='INSERT' THEN 'created' ELSE 'updated' END,
 jsonb_build_object('old',CASE WHEN tg_op='INSERT' THEN NULL ELSE to_jsonb(old) END,
 'new',CASE WHEN tg_op='DELETE' THEN NULL ELSE to_jsonb(new) END)); RETURN coalesce(new,old); END $$;
CREATE FUNCTION public.guard_vocabulary_publish() RETURNS trigger LANGUAGE plpgsql
 AS $$ BEGIN RETURN NEW; END $$;
CREATE TRIGGER subscription_change_audit AFTER INSERT OR UPDATE ON public.user_subscriptions
 FOR EACH ROW EXECUTE FUNCTION private.audit_subscription_change();
CREATE TRIGGER vocabulary_publish_guard BEFORE UPDATE OF is_published ON public.vocabulary
 FOR EACH ROW EXECUTE FUNCTION public.guard_vocabulary_publish();
