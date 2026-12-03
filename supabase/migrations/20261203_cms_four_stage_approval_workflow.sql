-- Four-stage curriculum workflow: Draft -> Review -> Approved -> Published.
-- Repository migration only. Do not apply to Staging or Production without explicit approval.
begin;

alter table public.vocabulary
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;
alter table public.grammar_points
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;
alter table public.hsk_levels
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;
alter table public.units
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;
alter table public.lessons
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;
alter table public.lesson_activities
  add column if not exists workflow_status text not null default 'draft',
  add column if not exists submitted_at timestamptz,
  add column if not exists submitted_by uuid references auth.users(id),
  add column if not exists workflow_reviewed_at timestamptz,
  add column if not exists workflow_reviewed_by uuid references auth.users(id),
  add column if not exists workflow_review_notes text;

-- Preserve current publication state while migrating legacy rows.
update public.vocabulary set workflow_status=case when is_published then 'published' else 'draft' end;
update public.grammar_points set workflow_status=case when is_published then 'published' else 'draft' end;
update public.hsk_levels set workflow_status=case when is_published then 'published' else 'draft' end;
update public.units set workflow_status=case when is_published then 'published' else 'draft' end;
update public.lessons set workflow_status=case when is_published then 'published' else 'draft' end;
update public.lesson_activities set workflow_status=case when is_published then 'published' else 'draft' end;

alter table public.vocabulary add constraint vocabulary_workflow_status_check check (workflow_status in ('draft','review','approved','published'));
alter table public.grammar_points add constraint grammar_points_workflow_status_check check (workflow_status in ('draft','review','approved','published'));
alter table public.hsk_levels add constraint hsk_levels_workflow_status_check check (workflow_status in ('draft','review','approved','published'));
alter table public.units add constraint units_workflow_status_check check (workflow_status in ('draft','review','approved','published'));
alter table public.lessons add constraint lessons_workflow_status_check check (workflow_status in ('draft','review','approved','published'));
alter table public.lesson_activities add constraint lesson_activities_workflow_status_check check (workflow_status in ('draft','review','approved','published'));

-- Publication flag and workflow stage must never disagree.
alter table public.vocabulary add constraint vocabulary_workflow_publish_consistency check (is_published = (workflow_status='published'));
alter table public.grammar_points add constraint grammar_points_workflow_publish_consistency check (is_published = (workflow_status='published'));
alter table public.hsk_levels add constraint hsk_levels_workflow_publish_consistency check (is_published = (workflow_status='published'));
alter table public.units add constraint units_workflow_publish_consistency check (is_published = (workflow_status='published'));
alter table public.lessons add constraint lessons_workflow_publish_consistency check (is_published = (workflow_status='published'));
alter table public.lesson_activities add constraint lesson_activities_workflow_publish_consistency check (is_published = (workflow_status='published'));

-- Enforce legal transitions at the database boundary, not only in the UI.
create or replace function public.enforce_cms_workflow_transition()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
declare
  is_admin boolean;
  is_editor boolean;
begin
  select exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','superadmin')),
         exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor')
    into is_admin,is_editor;

  if tg_op='INSERT' then
    if new.workflow_status<>'draft' or new.is_published then
      raise exception 'CMS content must be created as Draft';
    end if;
    if not (is_admin or is_editor) then
      raise exception 'CMS role required';
    end if;
    return new;
  end if;

  if is_admin then
    if not (
      (old.workflow_status='draft' and new.workflow_status in ('draft','review')) or
      (old.workflow_status='review' and new.workflow_status in ('review','approved','draft')) or
      (old.workflow_status='approved' and new.workflow_status in ('approved','published','draft')) or
      (old.workflow_status='published' and new.workflow_status in ('published','draft'))
    ) then
      raise exception 'Invalid CMS workflow transition: % -> %',old.workflow_status,new.workflow_status;
    end if;
    if old.workflow_status in ('approved','published') and new.workflow_status=old.workflow_status
       and (to_jsonb(new)-'workflow_review_notes'-'workflow_reviewed_at'-'workflow_reviewed_by'-'submitted_at'-'submitted_by')
           is distinct from
           (to_jsonb(old)-'workflow_review_notes'-'workflow_reviewed_at'-'workflow_reviewed_by'-'submitted_at'-'submitted_by') then
      raise exception 'Move content back to Draft before editing approved or published content';
    end if;
    return new;
  end if;

  if is_editor and old.workflow_status='draft' and new.workflow_status in ('draft','review') and new.is_published=false then
    return new;
  end if;

  raise exception 'Insufficient role or invalid CMS workflow transition';
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities'] loop
    execute format('drop trigger if exists enforce_cms_workflow_transition on public.%I',t);
    execute format('create trigger enforce_cms_workflow_transition before insert or update on public.%I for each row execute function public.enforce_cms_workflow_transition()',t);
  end loop;
end $$;

-- Editors create Drafts and may submit Draft -> Review only.
-- Admin/SuperAdmin own Review -> Approved -> Published and all corrections.
do $$
declare t text; policy_name text;
begin
  foreach t in array array['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities'] loop
    policy_name := case t
      when 'grammar_points' then 'grammar'
      when 'hsk_levels' then 'levels'
      when 'lesson_activities' then 'activities'
      else t
    end;
    execute format('drop policy if exists %I on public.%I', 'cms '||policy_name||' insert', t);
    execute format('create policy %I on public.%I for insert to authenticated with check (
      workflow_status=''draft'' and is_published=false
      and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in (''admin'',''superadmin'',''editor''))
    )', 'cms '||policy_name||' insert', t);

    execute format('drop policy if exists %I on public.%I', 'cms '||policy_name||' update', t);
    execute format('create policy %I on public.%I for update to authenticated
      using (
        exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in (''admin'',''superadmin''))
        or (workflow_status=''draft'' and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role=''editor''))
      )
      with check (
        exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in (''admin'',''superadmin''))
        or (workflow_status in (''draft'',''review'') and is_published=false
          and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role=''editor''))
      )', 'cms '||policy_name||' update', t);
  end loop;
end $$;


-- Keep destructive CMS actions restricted to Admin/SuperAdmin (never Editor).
do $$
declare t text; policy_name text;
begin
  foreach t in array array['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities'] loop
    policy_name := case t
      when 'grammar_points' then 'grammar'
      when 'hsk_levels' then 'levels'
      when 'lesson_activities' then 'activities'
      else t
    end;
    execute format('drop policy if exists %I on public.%I', 'cms '||policy_name||' delete admin', t);
    execute format('create policy %I on public.%I for delete to authenticated using (
      exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in (''admin'',''superadmin''))
    )', 'cms '||policy_name||' delete admin', t);
  end loop;
end $$;

commit;
