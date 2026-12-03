-- Harden CMS workflow audit metadata against Editor writes.
-- Editors may edit Draft content and submit it for Review, but may not forge
-- reviewer identity, review timestamps, or review notes.
create or replace function public.enforce_cms_workflow_transition()
returns trigger
language plpgsql
set search_path = public
as $function$
declare
  is_admin boolean;
  is_editor boolean;
  content_changed boolean := false;
  parent_status text;
  parent_level_status text;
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
    if tg_table_name='units' then
      select workflow_status into parent_status from public.hsk_levels where id=new.hsk_level_id;
      if parent_status is distinct from 'draft' then
        raise exception 'A Unit can only be created under a Draft HSK level';
      end if;
    elsif tg_table_name='lessons' then
      select u.workflow_status,l.workflow_status
        into parent_status,parent_level_status
        from public.units u join public.hsk_levels l on l.id=u.hsk_level_id
       where u.id=new.unit_id;
      if parent_status is distinct from 'draft' or parent_level_status is distinct from 'draft' then
        raise exception 'A Lesson can only be created under Draft Unit and HSK level';
      end if;
    elsif tg_table_name='lesson_activities' then
      select workflow_status into parent_status from public.lessons where id=new.lesson_id;
      if parent_status is distinct from 'draft' then
        raise exception 'An Activity can only be created under a Draft Lesson';
      end if;
    end if;
    if is_editor and not is_admin then
      new.submitted_at := null;
      new.submitted_by := null;
      new.workflow_reviewed_at := null;
      new.workflow_reviewed_by := null;
      new.workflow_review_notes := null;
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

    if new.is_published is distinct from (new.workflow_status='published') then
      raise exception 'CMS publication flag must match workflow status';
    end if;

    -- Enforce publication prerequisites in the database, not only in the UI.
    if new.workflow_status='published' then
      if tg_table_name='hsk_levels' then
        if not exists(select 1 from public.units u where u.hsk_level_id=new.id) then
          raise exception 'Cannot publish an HSK level without at least one Unit';
        end if;
        if exists(select 1 from public.units u where u.hsk_level_id=new.id and u.workflow_status<>'published') then
          raise exception 'All Units must be Published before publishing an HSK level';
        end if;
      elsif tg_table_name='units' then
        if not exists(select 1 from public.lessons l where l.unit_id=new.id) then
          raise exception 'Cannot publish a Unit without at least one Lesson';
        end if;
        if exists(select 1 from public.lessons l where l.unit_id=new.id and l.workflow_status<>'published') then
          raise exception 'All Lessons must be Published before publishing a Unit';
        end if;
        select workflow_status into parent_status from public.hsk_levels where id=new.hsk_level_id;
        if parent_status not in ('approved','published') then
          raise exception 'Parent HSK level must be Approved before publishing a Unit';
        end if;
      elsif tg_table_name='lessons' then
        if exists(select 1 from public.lesson_activities a where a.lesson_id=new.id and a.workflow_status<>'published') then
          raise exception 'All Activities must be Published before publishing a Lesson';
        end if;
        select u.workflow_status,l.workflow_status
          into parent_status,parent_level_status
          from public.units u join public.hsk_levels l on l.id=u.hsk_level_id
         where u.id=new.unit_id;
        if parent_status not in ('approved','published') or parent_level_status not in ('approved','published') then
          raise exception 'Parent Unit and HSK level must be Approved before publishing a Lesson';
        end if;
      elsif tg_table_name='lesson_activities' then
        if not exists (
          select 1 from public.lessons le
          join public.units u on u.id=le.unit_id
          join public.hsk_levels l on l.id=u.hsk_level_id
          where le.id=new.lesson_id
            and le.workflow_status in ('approved','published')
            and u.workflow_status in ('approved','published')
            and l.workflow_status in ('approved','published')
        ) then
          raise exception 'Parent Lesson, Unit and HSK level must be Approved before publishing an Activity';
        end if;
      elsif tg_table_name='vocabulary' then
        if new.review_status is distinct from 'approved'
           or new.source_verified is distinct from true
           or btrim(coalesce(new.hanzi,''))=''
           or btrim(coalesce(new.pinyin,''))=''
           or btrim(coalesce(new.meaning_vi,''))='' then
          raise exception 'Vocabulary requires quality approval, verified source, Hanzi, Pinyin and Vietnamese meaning before publishing';
        end if;
      elsif tg_table_name='grammar_points' then
        if btrim(coalesce(new.title,''))='' or btrim(coalesce(new.explanation_vi,''))='' then
          raise exception 'Grammar content requires a title and Vietnamese explanation before publishing';
        end if;
      end if;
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

  if new.is_published is distinct from (new.workflow_status='published') then
    raise exception 'CMS publication flag must match workflow status';
  end if;

  if is_editor and old.workflow_status='draft' and new.workflow_status in ('draft','review') and new.is_published=false then
    -- Keep table-specific NEW/OLD field access inside its own branch.
    -- PL/pgSQL boolean expressions do not guarantee short-circuit evaluation;
    -- combining TG_TABLE_NAME with a table-specific record field can raise
    -- "record NEW has no field ..." on unrelated tables.
    if tg_table_name='hsk_levels' then
      if new.curriculum_version_id is distinct from old.curriculum_version_id then
        raise exception 'Editor cannot move an HSK level to another curriculum';
      end if;
    elsif tg_table_name='units' then
      if new.hsk_level_id is distinct from old.hsk_level_id then
        raise exception 'Editor cannot move a Unit to another HSK level';
      end if;
    elsif tg_table_name='lessons' then
      if new.unit_id is distinct from old.unit_id then
        raise exception 'Editor cannot move a Lesson to another Unit';
      end if;
    elsif tg_table_name='lesson_activities' then
      if new.lesson_id is distinct from old.lesson_id then
        raise exception 'Editor cannot move an Activity to another Lesson';
      end if;
    end if;
    if new.workflow_review_notes is distinct from old.workflow_review_notes then
      raise exception 'Editor cannot change CMS reviewer notes';
    end if;

    if new.workflow_status='review' then
      -- Submission metadata is generated by the database, not trusted from the client.
      new.submitted_at := now();
      new.submitted_by := (select auth.uid());
      new.workflow_reviewed_at := null;
      new.workflow_reviewed_by := null;
    else
      if new.submitted_at is distinct from old.submitted_at
         or new.submitted_by is distinct from old.submitted_by
         or new.workflow_reviewed_at is distinct from old.workflow_reviewed_at
         or new.workflow_reviewed_by is distinct from old.workflow_reviewed_by then
        raise exception 'Editor cannot modify CMS workflow audit metadata';
      end if;
    end if;

    if tg_table_name='vocabulary' then
      if new.review_status is distinct from old.review_status
         or new.source_verified is distinct from old.source_verified
         or new.review_notes is distinct from old.review_notes
         or new.quality_flags is distinct from old.quality_flags
         or new.reviewed_at is distinct from old.reviewed_at
         or new.reviewed_by is distinct from old.reviewed_by then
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
$function$;
