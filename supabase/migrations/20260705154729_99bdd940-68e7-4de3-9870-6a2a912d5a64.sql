
REVOKE ALL ON public.fir_mv_totals, public.fir_mv_by_year, public.fir_mv_by_district,
  public.fir_mv_by_crime_group, public.fir_mv_by_crime_head, public.fir_mv_by_month,
  public.fir_mv_by_year_district, public.fir_mv_by_year_crime_group,
  public.fir_mv_victim_by_crime, public.fir_mv_top_units, public.fir_mv_complaint_mode,
  public.fir_mv_fir_stage, public.fir_mv_place, public.fir_mv_yearly_trend,
  public.fir_mv_geo_districts, public.fir_mv_filter_options
FROM anon, authenticated;

-- Ensure analytics functions still work (they run as invoker; switch to definer so they can read MVs)
ALTER FUNCTION public.fir_kpi_totals(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_year(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_district(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_crime_group(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_crime_head(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_month(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_year_district(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_year_crime_group(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_victim_demographics(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_victim_demographics_by_crime(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_accused_vs_arrested(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_top_units(bigint[],text[],text[],text[],int) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_complaint_mode(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_fir_stage(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_by_place(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_yearly_trend(bigint[],text[],text[],text[]) SECURITY DEFINER;
ALTER FUNCTION public.fir_geo_districts() SECURITY DEFINER;
ALTER FUNCTION public.fir_filter_options() SECURITY DEFINER;
