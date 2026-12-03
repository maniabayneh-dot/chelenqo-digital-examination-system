-- CHELENQO teacher profile correction
-- Prepared on the free GitHub feature branch only.
-- NOT APPLIED to Supabase production. Review and apply only when explicitly approved.
-- Existing teacher account and subject assignment are preserved.
begin;

update public.profiles
set grade_level = 12,
    section = null,
    stream = 'Natural Science'
where id = 'ad5f65cc-70f5-4a13-be82-8092fe9622e3'
  and role = 'teacher'
  and school_id = 'CHELENQO';

-- Safety check: this migration must affect exactly the intended existing profile.
do $$
begin
  if not exists (
    select 1
    from public.profiles
    where id = 'ad5f65cc-70f5-4a13-be82-8092fe9622e3'
      and role = 'teacher'
      and school_id = 'CHELENQO'
      and grade_level = 12
      and section is null
      and stream = 'Natural Science'
  ) then
    raise exception 'Teacher profile correction did not complete as expected.';
  end if;
end $$;

commit;
