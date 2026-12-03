-- Harden the CMS workflow boundary around the legacy vocabulary quality gate.
-- Content edits invalidate prior source verification and quality approval.
begin;

create or replace function public.enforce_cms_workflow_transition()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
declare
  is_admin boolean;
  is_editor boolean;
  content_changed boolean := false;
  protected_changed boolean := false;
begin
  select
    exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','superadmin')),
    exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor')
  into is_admin,is_editor;

  if tg_op='INSERT' then
    if new.workflow_status<>'draft' or new.is_published then
      raise exception 'CMS content must be created as Draft';
    end if;
    if not (is_admin or is_editor) then
      raise exception 'CMS role required';
    end if;
    if tg_table_name='vocabulary' then
      new.review_status := 'draft';
      new.source_verified := false;
      new.review_notes := null;
      new.reviewed_at := null;
      new.reviewed_by := null;
    end if;
    return new;
  end if;

  if tg_table_name='vocabulary' then
    content_changed :=
      (to_jsonb(new) - array[
        'workflow_status','is_published','submitted_at','submitted_by',
        'workflow_reviewed_at','workflow_reviewed_by','workflow_review_notes',
        'review_status','source_verified','review_notes','quality_flags','reviewed_at','reviewed_by'
      ]) is distinct from
      (to_jsonb(old) - array[
        'workflow_status','is_published','submitted_at','submitted_by',
        'workflow_reviewed_at','workflow_reviewed_by','workflow_review_notes',
        'review_status','source_verified','review_notes','quality_flags','reviewed_at','reviewed_by'
      ]);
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

    if tg_table_name='vocabulary' and content_changed then
      new.review_status := 'needs_review';
      new.source_verified := false;
      new.review_notes := null;
      new.reviewed_at := null;
      new.reviewed_by := null;
    end if;
    return new;
  end if;

  if is_editor and old.workflow_status='draft' and new.workflow_status in ('draft','review') and new.is_published=false then
    if tg_table_name='vocabulary' then
      protected_changed :=
        (to_jsonb(new) - array[
          'workflow_status','is_published','submitted_at','submitted_by',
          'workflow_reviewed_at','workflow_reviewed_by','workflow_review_notes'
        ]) is distinct from
        (to_jsonb(old) - array[
          'workflow_status','is_published','submitted_at','submitted_by',
          'workflow_reviewed_at','workflow_reviewed_by','workflow_review_notes'
        ]);
      if not content_changed and protected_changed then
        raise exception 'Editor cannot change vocabulary quality-review fields';
      end if;
      if content_changed then
        new.review_status := 'needs_review';
        new.source_verified := false;
        new.review_notes := null;
        new.reviewed_at := null;
        new.reviewed_by := null;
      end if;
    end if;
    return new;
  end if;

  raise exception 'Insufficient role or invalid CMS workflow transition';
end;
$$;

commit;
