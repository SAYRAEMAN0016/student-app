-- ============================================================================
-- Student Record Management System — Supabase PostgreSQL SQL Schema
-- Run this in Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ============================================================================

-- TABLE 1: departments (stores university departments)
CREATE TABLE IF NOT EXISTS public.departments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.departments (code, name) VALUES
  ('CS', 'Computer Science'),
  ('SE', 'Software Engineering'),
  ('DS', 'Data Science'),
  ('EE', 'Electrical Engineering'),
  ('ME', 'Mechanical Engineering'),
  ('BA', 'Business Administration'),
  ('MATH', 'Mathematics')
ON CONFLICT (name) DO NOTHING;

-- TABLE 2: students (stores full student records + sync metadata)
CREATE TABLE IF NOT EXISTS public.students (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL CHECK (char_length(trim(name)) >= 2),
  roll_number TEXT NOT NULL UNIQUE,
  registration_number TEXT NOT NULL UNIQUE,
  email TEXT DEFAULT '',
  phone TEXT NOT NULL,
  department TEXT NOT NULL,
  department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL,
  semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 12),
  session_year TEXT DEFAULT '',
  gender TEXT DEFAULT '',
  cgpa DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (cgpa BETWEEN 0.0 AND 4.0),
  address TEXT DEFAULT '',
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_students_department ON public.students(department);
CREATE INDEX IF NOT EXISTS idx_students_updated_at ON public.students(updated_at DESC);

-- Trigger to automatically link department_id from department name
CREATE OR REPLACE FUNCTION public.link_student_department()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  SELECT id INTO NEW.department_id
  FROM public.departments
  WHERE LOWER(name) = LOWER(NEW.department)
  LIMIT 1;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_link_student_department ON public.students;
CREATE TRIGGER trg_link_student_department
BEFORE INSERT OR UPDATE OF department ON public.students
FOR EACH ROW
EXECUTE FUNCTION public.link_student_department();

-- Row Level Security (RLS) & API Role Grants
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.departments TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.students TO anon, authenticated;

DROP POLICY IF EXISTS "departments_all_access" ON public.departments;
CREATE POLICY "departments_all_access"
ON public.departments
FOR ALL
TO anon, authenticated
USING (true)
WITH CHECK (true);

DROP POLICY IF EXISTS "students_all_access" ON public.students;
CREATE POLICY "students_all_access"
ON public.students
FOR ALL
TO anon, authenticated
USING (true)
WITH CHECK (true);
