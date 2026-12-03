-- Ensure SuperAdmin can read all CMS workflow states, matching Admin access.
-- Public/anonymous access remains limited to published content by existing policies.
begin;

do $$
declare
  t text;
  policy_name text;
begin
  foreach t in array array['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities'] loop
    policy_name := case t
      when 'grammar_points' then 'grammar'
      when 'hsk_levels' then 'levels'
      when 'lesson_activities' then 'activities'
      else t
    end;

    execute format('drop policy if exists %I on public.%I', 'cms '||policy_name||' read', t);
    execute format(
      'create policy %I on public.%I for select to authenticated using (
        is_published=true
        or exists (
          select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid())
            and ur.role in (''admin'',''superadmin'',''editor'')
        )
      )',
      'cms '||policy_name||' read',
      t
    );
  end loop;
end $$;

commit;
