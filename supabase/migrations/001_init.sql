-- Skema awal KosFinder (Versi 1) sesuai docs/ARCHITECTURE.md
-- Jalankan migrasi ini di Supabase SQL Editor atau Supabase CLI.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS public.kos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  area text NOT NULL,
  monthly_price integer NOT NULL CHECK (monthly_price > 0),
  facilities text[] NOT NULL DEFAULT '{}',
  is_available boolean NOT NULL DEFAULT true,
  description text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Trigger untuk memperbarui kolom updated_at otomatis saat UPDATE
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_kos_updated_at ON public.kos;
CREATE TRIGGER trg_kos_updated_at
BEFORE UPDATE ON public.kos
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();

-- Aktifkan Row Level Security (RLS)
ALTER TABLE public.kos ENABLE ROW LEVEL SECURITY;

-- Kebijakan akses SELECT: publik (anon & authenticated) boleh membaca seluruh data kos
DROP POLICY IF EXISTS "Publik dapat melihat daftar kos" ON public.kos;
CREATE POLICY "Publik dapat melihat daftar kos"
  ON public.kos
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- Kebijakan akses INSERT: hanya Pemilik Kos terautentikasi untuk owner_id miliknya
DROP POLICY IF EXISTS "Pemilik dapat menambah kos miliknya" ON public.kos;
CREATE POLICY "Pemilik dapat menambah kos miliknya"
  ON public.kos
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = owner_id);

-- Kebijakan akses UPDATE: hanya Pemilik Kos terautentikasi pada baris miliknya
DROP POLICY IF EXISTS "Pemilik dapat mengubah kos miliknya" ON public.kos;
CREATE POLICY "Pemilik dapat mengubah kos miliknya"
  ON public.kos
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- Kebijakan akses DELETE: hanya Pemilik Kos terautentikasi pada baris miliknya
DROP POLICY IF EXISTS "Pemilik dapat menghapus kos miliknya" ON public.kos;
CREATE POLICY "Pemilik dapat menghapus kos miliknya"
  ON public.kos
  FOR DELETE
  TO authenticated
  USING (auth.uid() = owner_id);
