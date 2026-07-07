
CREATE INDEX IF NOT EXISTS idx_fir_year ON public.fir_details ("FIR_YEAR");
CREATE INDEX IF NOT EXISTS idx_fir_district ON public.fir_details ("District_Name");
CREATE INDEX IF NOT EXISTS idx_fir_crime_group ON public.fir_details ("CrimeGroup_Name");
CREATE INDEX IF NOT EXISTS idx_fir_crime_head ON public.fir_details ("CrimeHead_Name");
CREATE INDEX IF NOT EXISTS idx_fir_stage ON public.fir_details ("FIR_Stage");
CREATE INDEX IF NOT EXISTS idx_fir_month ON public.fir_details ("FIR_MONTH");
CREATE INDEX IF NOT EXISTS idx_fir_year_district ON public.fir_details ("FIR_YEAR","District_Name");
CREATE INDEX IF NOT EXISTS idx_fir_year_crime_group ON public.fir_details ("FIR_YEAR","CrimeGroup_Name");
CREATE INDEX IF NOT EXISTS idx_fir_unit ON public.fir_details ("UnitName");
CREATE INDEX IF NOT EXISTS idx_fir_latlng ON public.fir_details ("District_Name") WHERE "Latitude" IS NOT NULL AND "Latitude" <> '';
ANALYZE public.fir_details;
