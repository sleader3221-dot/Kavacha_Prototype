
-- Fix search_path for helper functions
ALTER FUNCTION public._fir_where(bigint[], text[], text[], text[]) SET search_path = public;
ALTER FUNCTION public._fir_wc(bigint[], text[], text[], text[]) SET search_path = public;

-- Revoke public execute on SECURITY DEFINER event-trigger function (not meant to be user-callable)
REVOKE ALL ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated;

-- Enable RLS on fir_details and allow public read (dashboard is public analytics)
ALTER TABLE public.fir_details ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public read access to FIR details"
  ON public.fir_details FOR SELECT
  TO anon, authenticated
  USING (true);
