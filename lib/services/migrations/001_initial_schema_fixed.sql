-- ============================================
-- CoiffPro App - Supabase Migration Schema (Fixed)
-- ============================================
-- Run ONCE via Supabase SQL Editor or CLI:
--   supabase db execute < lib/services/migrations/001_initial_schema_fixed.sql
--
-- Fix: remove SQL*Plus-style "line starting with lib" artifacts and ensure the script is plain SQL.
-- ============================================

-- ============================================
-- TABLES
-- ============================================

CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  password_hash TEXT,
  role TEXT NOT NULL DEFAULT 'client' CHECK (role IN ('client', 'barber')),
  phone TEXT,
  address TEXT,
  profile_image TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.haircut_styles (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  barber_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  price NUMERIC(10, 2) NOT NULL DEFAULT 0,
  image_url TEXT NOT NULL DEFAULT '',
  is_local_path BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.time_slots (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  barber_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  date_time TIMESTAMPTZ NOT NULL,
  is_booked BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.appointments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  client_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  client_name TEXT NOT NULL DEFAULT '',
  barber_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  barber_name TEXT NOT NULL DEFAULT '',
  slot_id UUID REFERENCES public.time_slots(id) ON DELETE SET NULL,
  date_time TIMESTAMPTZ NOT NULL,
  style_id UUID REFERENCES public.haircut_styles(id) ON DELETE SET NULL,
  style_name TEXT NOT NULL DEFAULT '',
  price NUMERIC(10, 2) NOT NULL DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL DEFAULT '',
  message TEXT NOT NULL DEFAULT '',
  type TEXT NOT NULL DEFAULT 'appointment' CHECK (type IN ('appointment', 'validation', 'cancellation')),
  appointment_id UUID REFERENCES public.appointments(id) ON DELETE CASCADE,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================
-- INDEXES
-- ============================================

CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_haircut_styles_barber ON public.haircut_styles(barber_id);
CREATE INDEX IF NOT EXISTS idx_time_slots_barber ON public.time_slots(barber_id);
CREATE INDEX IF NOT EXISTS idx_time_slots_booking ON public.time_slots(barber_id, is_booked);
CREATE INDEX IF NOT EXISTS idx_appointments_client ON public.appointments(client_id);
CREATE INDEX IF NOT EXISTS idx_appointments_barber ON public.appointments(barber_id);
CREATE INDEX IF NOT EXISTS idx_appointments_status ON public.appointments(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON public.notifications(user_id);

-- ============================================
-- AUTO-CREATE PROFILE ON SIGNUP
-- ============================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, name, email, password_hash, role, phone, address, profile_image, created_at)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'name', 'Utilisateur'),
    NEW.email,
    '',
    COALESCE(NEW.raw_user_meta_data->>'role', 'client'),
    COALESCE(NEW.raw_user_meta_data->>'phone', NULL),
    COALESCE(NEW.raw_user_meta_data->>'address', NULL),
    COALESCE(NEW.raw_user_meta_data->>'profile_image', NULL),
    NOW()
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;Échec de l'exécution de la requête SQL : ERREUR : 42601 : erreur de syntaxe à proximité de « lib »
LIGNE 1 : lib/services/migrations/001_initial_schema.sql (une fois)


DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- =========================================Échec de l'exécution de la requête SQL : ERREUR : 42601 : erreur de syntaxe à proximité de « lib »
LIGNE 1 : lib/services/migrations/001_initial_schema.sql (une fois)
===
-- RLS POLICIES
-- ============================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.haircut_styles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.time_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Profiles
CREATE POLICY IF NOT EXISTS "Allow read access to all profiles" ON public.profiles
  FOR SELECT USING (true);
CREATE POLICY IF NOT EXISTS "Allow insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY IF NOT EXISTS "Allow update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Haircut styles
CREATE POLICY IF NOT EXISTS "Allow read all styles" ON public.haircut_styles
  FOR SELECT USING (true);
CREATE POLICY IF NOT EXISTS "Allow insert styles" ON public.haircut_styles
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    )
  );
CREATE POLICY IF NOT EXISTS "Allow update own styles" ON public.haircut_styles
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    ) AND barber_id = auth.uid()
  );
CREATE POLICY IF NOT EXISTS "Allow delete own styles" ON public.haircut_styles
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    ) AND barber_id = auth.uid()
  );

-- Time slots
CREATE POLICY IF NOT EXISTS "Allow read all slots" ON public.time_slots
  FOR SELECT USING (true);
CREATE POLICY IF NOT EXISTS "Allow insert slots" ON public.time_slots
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    ) AND barber_id = auth.uid()
  );
CREATE POLICY IF NOT EXISTS "Allow update own slots" ON public.time_slots
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    ) AND barber_id = auth.uid()
  );
CREATE POLICY IF NOT EXISTS "Allow delete own slots" ON public.time_slots
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    ) AND barber_id = auth.uid()
  );

-- Appointments
CREATE POLICY IF NOT EXISTS "Allow read client appointments" ON public.appointments
  FOR SELECT USING (
    auth.uid() = client_id OR
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    )
  );
CREATE POLICY IF NOT EXISTS "Allow insert appointments" ON public.appointments
  FOR INSERT WITH CHECK (auth.uid() = client_id);
CREATE POLICY IF NOT EXISTS "Allow update appointments" ON public.appointments
  FOR UPDATE USING (
    auth.uid() = client_id OR
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid() AND profiles.role = 'barber'
    )
  );

-- Notifications
CREATE POLICY IF NOT EXISTS "Allow read own notifications" ON public.notifications
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY IF NOT EXISTS "Allow insert notifications" ON public.notifications
  FOR INSERT WITH CHECK (true);
CREATE POLICY IF NOT EXISTS "Allow update own notifications" ON public.notifications
  FOR UPDATE USING (auth.uid() = user_id);

-- ============================================
-- REALTIME
-- ============================================

ALTER PUBLICATION supabase_realtime ADD TABLE IF NOT EXISTS public.appointments;
ALTER PUBLICATION supabase_realtime ADD TABLE IF NOT EXISTS public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE IF NOT EXISTS public.time_slots;

-- ============================================
-- MIGRATION RUNNER FUNCTION
-- ============================================

CREATE OR REPLACE FUNCTION public.run_coiffpro_migrations()
RETURNS JSONB AS $$
DECLARE
  missing_tables TEXT[] := ARRAY[]::TEXT[];
  result JSONB;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'profiles') THEN
    missing_tables := missing_tables || 'profiles';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'haircut_styles') THEN
    missing_tables := missing_tables || 'haircut_styles';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'time_slots') THEN
    missing_tables := missing_tables || 'time_slots';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'appointments') THEN
    missing_tables := missing_tables || 'appointments';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname = 'public' AND tablename = 'notifications') THEN
    missing_tables := missing_tables || 'notifications';
  END IF;

  result := jsonb_build_object(
    'success', array_length(missing_tables, 1) IS NULL,
    'missing_tables', to_jsonb(missing_tables),
    'message', CASE
      WHEN array_length(missing_tables, 1) IS NULL
      THEN 'All tables exist'
      ELSE 'Missing tables: ' || array_to_string(missing_tables, ', ')
    END
  );

  RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

