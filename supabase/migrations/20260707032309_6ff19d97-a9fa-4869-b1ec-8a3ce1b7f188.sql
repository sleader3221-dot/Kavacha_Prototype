
-- Revoke EXECUTE from anon/authenticated on internal helpers (should not be exposed via API)
REVOKE EXECUTE ON FUNCTION public._fir_exec(text) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public._fir_where(bigint[], text[], text[], text[]) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public._fir_wc(bigint[], text[], text[], text[]) FROM PUBLIC, anon, authenticated;

-- Convert public-facing analytics functions to SECURITY INVOKER so they run with the caller's permissions.
-- The underlying fir_details table already permits public read access, so functionality is preserved.
ALTER FUNCTION public.fir_by_district(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_kpi_totals(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_year(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_geo_districts() SECURITY INVOKER;
ALTER FUNCTION public.fir_filter_options() SECURITY INVOKER;
ALTER FUNCTION public.fir_by_crime_group(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_crime_head(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_month(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_year_district(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_year_crime_group(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_victim_demographics(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_victim_demographics_by_crime(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_accused_vs_arrested(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_top_units(bigint[], text[], text[], text[], integer) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_complaint_mode(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_fir_stage(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_by_place(bigint[], text[], text[], text[]) SECURITY INVOKER;
ALTER FUNCTION public.fir_yearly_trend(bigint[], text[], text[], text[]) SECURITY INVOKER;

-- Grant read access on the materialized views to anon/authenticated so INVOKER functions can read them.
GRANT SELECT ON public.fir_mv_by_district TO anon, authenticated;
GRANT SELECT ON public.fir_mv_totals TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_year TO anon, authenticated;
GRANT SELECT ON public.fir_mv_geo_districts TO anon, authenticated;
GRANT SELECT ON public.fir_mv_filter_options TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_crime_group TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_crime_head TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_month TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_year_district TO anon, authenticated;
GRANT SELECT ON public.fir_mv_by_year_crime_group TO anon, authenticated;
GRANT SELECT ON public.fir_mv_victim_by_crime TO anon, authenticated;
GRANT SELECT ON public.fir_mv_top_units TO anon, authenticated;
GRANT SELECT ON public.fir_mv_complaint_mode TO anon, authenticated;
GRANT SELECT ON public.fir_mv_fir_stage TO anon, authenticated;
GRANT SELECT ON public.fir_mv_place TO anon, authenticated;
GRANT SELECT ON public.fir_mv_yearly_trend TO anon, authenticated;
