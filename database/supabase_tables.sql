-- ============================================================================
-- Student Record Management System — Supabase PostgreSQL SQL Schema (UPDATED)
-- Run this in Supabase Dashboard -> SQL Editor -> New Query -> Run
-- Ye code purani table ko delete NAHI karega, usko update karega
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
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL CHECK (char_length(trim(name)) >= 2),
  roll_number TEXT NOT NULL UNIQUE,
  registration_number TEXT NOT NULL UNIQUE,
  email TEXT DEFAULT '',
  phone TEXT NOT NULL,
  department TEXT NOT NULL,
  department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL,
  semester INTEGER NOT NULL DEFAULT 1 CHECK (semester BETWEEN 1 AND 12),
  session_year TEXT DEFAULT '',
  gender TEXT DEFAULT '',
  cgpa DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (cgpa BETWEEN 0.0 AND 4.0),
  address TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'Active',
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- MIGRATION: Agar table pehle se bani hui hai to usko is schema jaisa banao
-- ============================================================================

-- 1. Missing columns add karo (agar pehle se hain to kuch nahi hoga)
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS email TEXT DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS department TEXT DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS department_id UUID REFERENCES public.departments(id) ON DELETE SET NULL;
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS session_year TEXT DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS gender TEXT DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS address TEXT DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'Active';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS is_deleted BOOLEAN DEFAULT FALSE;
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS session TEXT DEFAULT '';

-- 2. Purane galat naam wale columns ko theek karo
-- Agar 'session' hai to uska data 'session_year' me copy karo
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='students' AND column_name='session') THEN
    UPDATE public.students SET session_year = COALESCE(NULLIF(session_year,''), session) WHERE session_year IS NULL OR session_year = '';
  END IF;
END $$;

-- 3. Type fix: semester TEXT -> INTEGER (tumhari purani table me TEXT tha)
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='students' AND column_name='semester' AND data_type='text') THEN
    ALTER TABLE public.students ALTER COLUMN semester TYPE INTEGER USING NULLIF(regexp_replace(semester, '[^0-9]', '', 'g'), '')::INTEGER;
    ALTER TABLE public.students ALTER COLUMN semester SET DEFAULT 1;
  END IF;
END $$;

-- 4. Type fix: cgpa NUMERIC -> DOUBLE PRECISION
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='students' AND column_name='cgpa' AND data_type='numeric') THEN
    ALTER TABLE public.students ALTER COLUMN cgpa TYPE DOUBLE PRECISION USING cgpa::DOUBLE PRECISION;
  END IF;
END $$;

-- 5. id ka default lagao agar nahi hai
ALTER TABLE public.students ALTER COLUMN id SET DEFAULT gen_random_uuid();

CREATE INDEX IF NOT EXISTS idx_students_department ON public.students(department);
CREATE INDEX IF NOT EXISTS idx_students_updated_at ON public.students(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_students_roll_number ON public.students(roll_number);

-- Trigger to automatically link department_id from department name
CREATE OR REPLACE FUNCTION public.link_student_department()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  SELECT id INTO NEW.department_id
  FROM public.departments
  WHERE LOWER(TRIM(name)) = LOWER(TRIM(NEW.department))
  LIMIT 1;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_link_student_department ON public.students;
CREATE TRIGGER trg_link_student_department
BEFORE INSERT OR UPDATE OF department ON public.students
FOR EACH ROW
EXECUTE FUNCTION public.link_student_department();

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_update_updated_at ON public.students;
CREATE TRIGGER trg_update_updated_at
BEFORE UPDATE ON public.students
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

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

-- Schema cache refresh
NOTIFY pgrst, 'reload schema';