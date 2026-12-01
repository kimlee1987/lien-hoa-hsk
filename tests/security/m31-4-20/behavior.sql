-- Synthetic behavior assertions after candidate SQL. ON_ERROR_STOP required.
SET request.jwt.claim.sub='20000000-0000-0000-0000-000000000001';
-- Subscription insert event payload allowlist
INSERT INTO public.user_subscriptions(id,user_id,plan_code,status,provider,provider_reference,activation_note)
VALUES('30000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','basic','active','manual','PRIVATE-REF','sensitive note');
DO $$ DECLARE e public.subscription_events%ROWTYPE; BEGIN
 SELECT * INTO e FROM public.subscription_events WHERE subscription_id='30000000-0000-0000-0000-000000000001';
 IF e.actor_id IS DISTINCT FROM auth.uid() OR e.event_type<>'created' THEN RAISE EXCEPTION 'audit actor/event mismatch'; END IF;
 IF e.details::text LIKE '%PRIVATE-REF%' OR e.details::text LIKE '%sensitive note%' THEN RAISE EXCEPTION 'audit leaked excluded data'; END IF;
 IF NOT (e.details ? 'new') OR NOT (e.details->'new' ? 'plan_code') THEN RAISE EXCEPTION 'audit allowlist missing fields'; END IF;
END $$;
UPDATE public.user_subscriptions SET status='paused' WHERE id='30000000-0000-0000-0000-000000000001';
DO $$ BEGIN IF (SELECT count(*) FROM public.subscription_events WHERE subscription_id='30000000-0000-0000-0000-000000000001')<>2 THEN RAISE EXCEPTION 'audit UPDATE event missing'; END IF; END $$;

-- Publish guard INSERT tests: reject unapproved, NULL review status, unverified, and blank required fields.
DO $$ BEGIN
 BEGIN INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(true,'draft',true,'好','hǎo','tốt');
 RAISE EXCEPTION 'unapproved insert unexpectedly accepted'; EXCEPTION WHEN raise_exception THEN IF SQLERRM='unapproved insert unexpectedly accepted' THEN RAISE; END IF; END;
 BEGIN INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(true,NULL,true,'好','hǎo','tốt');
 RAISE EXCEPTION 'NULL review status unexpectedly accepted'; EXCEPTION WHEN raise_exception THEN IF SQLERRM='NULL review status unexpectedly accepted' THEN RAISE; END IF; END;
 BEGIN INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(true,'approved',false,'好','hǎo','tốt');
 RAISE EXCEPTION 'unverified insert unexpectedly accepted'; EXCEPTION WHEN raise_exception THEN IF SQLERRM='unverified insert unexpectedly accepted' THEN RAISE; END IF; END;
 BEGIN INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(true,'approved',true,' ','hǎo','tốt');
 RAISE EXCEPTION 'blank text unexpectedly accepted'; EXCEPTION WHEN raise_exception THEN IF SQLERRM='blank text unexpectedly accepted' THEN RAISE; END IF; END;
END $$;
INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(true,'approved',true,'好','hǎo','tốt');
INSERT INTO public.vocabulary(is_published,review_status,source_verified,hanzi,pinyin,meaning_vi) VALUES(false,'approved',true,'学','xué','học');
UPDATE public.vocabulary SET is_published=true WHERE hanzi='学';
DO $$ BEGIN IF (SELECT count(*) FROM public.vocabulary WHERE is_published=true)<>2 THEN RAISE EXCEPTION 'approved publish flow did not pass'; END IF; END $$;
