-- CHELENQO: teacher-only result access for assigned subjects.
-- Apply only after review; this file is not executed against production by this commit.
CREATE OR REPLACE FUNCTION public.teacher_get_assigned_subject_results(
  p_grade_level integer DEFAULT NULL,
  p_section text DEFAULT NULL,
  p_stream text DEFAULT NULL,
  p_subject_id uuid DEFAULT NULL,
  p_exam_id uuid DEFAULT NULL
)
RETURNS TABLE(
  student_id uuid,
  student_code text,
  student_name text,
  grade_level integer,
  section text,
  stream text,
  subject_id uuid,
  subject_name text,
  exam_id uuid,
  exam_title text,
  semester text,
  academic_year text,
  score numeric,
  total_marks integer,
  percentage numeric,
  status text,
  submitted_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_uid uuid := (SELECT auth.uid());
BEGIN
  IF v_uid IS NULL OR NOT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = v_uid
      AND p.role = 'teacher'
      AND p.school_id = 'CHELENQO'
  ) THEN
    RAISE EXCEPTION 'CHELENQO teacher access required';
  END IF;

  IF p_grade_level IS NOT NULL AND p_grade_level NOT BETWEEN 9 AND 12 THEN
    RAISE EXCEPTION 'Grade level must be between 9 and 12';
  END IF;
  IF p_stream IS NOT NULL AND p_stream NOT IN ('General','Natural Science','Social Science') THEN
    RAISE EXCEPTION 'Invalid stream';
  END IF;

  RETURN QUERY
  SELECT
    p.id,
    p.student_code,
    p.full_name,
    p.grade_level,
    p.section,
    COALESCE(p.stream, CASE WHEN p.grade_level <= 10 THEN 'General' ELSE 'Unassigned' END),
    s.id,
    s.subject_name,
    e.id,
    e.title,
    e.semester,
    e.academic_year,
    ea.score,
    e.total_marks,
    ROUND((ea.score / NULLIF(e.total_marks, 0)) * 100, 2),
    ea.status,
    ea.submitted_at
  FROM public.exam_attempts ea
  JOIN public.profiles p ON p.id = ea.student_id
  JOIN public.exams e ON e.id = ea.exam_id
  LEFT JOIN public.subjects s ON s.id = e.subject_id
  WHERE p.school_id = 'CHELENQO'
    AND p.role = 'student'
    AND e.grade_level = p.grade_level
    AND ea.status IN ('submitted','graded')
    AND (p_grade_level IS NULL OR p.grade_level = p_grade_level)
    AND (p_section IS NULL OR p.section = p_section)
    AND (p_stream IS NULL OR p.stream = p_stream OR
         (p_stream = 'General' AND p.grade_level <= 10 AND p.stream IS NULL))
    AND (p_subject_id IS NULL OR e.subject_id = p_subject_id)
    AND (p_exam_id IS NULL OR e.id = p_exam_id)
    AND EXISTS (
      SELECT 1
      FROM public.teacher_subject_assignments tsa
      WHERE tsa.teacher_id = v_uid
        AND tsa.subject_id = e.subject_id
    )
  ORDER BY p.grade_level, p.stream, p.section, p.full_name, e.title;
END;
$function$;

REVOKE ALL ON FUNCTION public.teacher_get_assigned_subject_results(integer,text,text,uuid,uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.teacher_get_assigned_subject_results(integer,text,text,uuid,uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.teacher_get_assigned_subject_results(integer,text,text,uuid,uuid) TO authenticated;
