# Teacher assigned-subject results SQL

Review `teacher_assigned_subject_results.sql` before applying it to the Supabase production project.

- This SQL is intentionally committed as a review artifact; it has not been executed.
- It creates a teacher-only RPC that checks the signed-in CHELENQO teacher and intersects results with `teacher_subject_assignments`.
- The frontend calls this RPC only from the teacher dashboard.
- Apply the SQL using the Supabase migration workflow only after reviewing the function and confirming the target project.
- Email delivery is not enabled in this change. An admin Gmail address is a recipient only; automatic sending still needs a verified email provider and a server-side API secret.
