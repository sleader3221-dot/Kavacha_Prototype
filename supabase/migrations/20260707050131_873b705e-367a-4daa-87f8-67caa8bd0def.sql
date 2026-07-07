-- 1. Lock down fir_details: drop broad public policy, revoke direct anon/auth SELECT.
--    All app reads happen through SECURITY DEFINER RPCs which bypass RLS.
DROP POLICY IF EXISTS "Public read access to FIR details" ON public.fir_details;
REVOKE SELECT, INSERT, UPDATE, DELETE ON public.fir_details FROM anon, authenticated;
GRANT ALL ON public.fir_details TO service_role;

-- 2. Storage: restrict fir-data bucket
CREATE POLICY "fir_data_read_authenticated"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (bucket_id = 'fir-data');

CREATE POLICY "fir_data_service_write"
  ON storage.objects FOR INSERT
  TO service_role
  WITH CHECK (bucket_id = 'fir-data');

CREATE POLICY "fir_data_service_update"
  ON storage.objects FOR UPDATE
  TO service_role
  USING (bucket_id = 'fir-data')
  WITH CHECK (bucket_id = 'fir-data');

CREATE POLICY "fir_data_service_delete"
  ON storage.objects FOR DELETE
  TO service_role
  USING (bucket_id = 'fir-data');