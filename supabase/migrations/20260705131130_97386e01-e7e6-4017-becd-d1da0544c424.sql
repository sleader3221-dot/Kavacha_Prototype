
-- Indexes to speed up dashboard aggregations
CREATE INDEX IF NOT EXISTS idx_fir_year ON public.fir_details ("FIR_YEAR");
CREATE INDEX IF NOT EXISTS idx_fir_district ON public.fir_details ("District_Name");
CREATE INDEX IF NOT EXISTS idx_fir_crime_group ON public.fir_details ("CrimeGroup_Name");
CREATE INDEX IF NOT EXISTS idx_fir_stage ON public.fir_details ("FIR_Stage");
CREATE INDEX IF NOT EXISTS idx_fir_unit ON public.fir_details ("UnitName");
CREATE INDEX IF NOT EXISTS idx_fir_month ON public.fir_details ("FIR_MONTH");

-- WHERE clause builder
CREATE OR REPLACE FUNCTION public._fir_where(p_years bigint[], p_districts text[], p_crime_groups text[], p_fir_stages text[])
RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT COALESCE(concat_ws(' AND ',
    CASE WHEN p_years IS NOT NULL AND cardinality(p_years) > 0 THEN format('"FIR_YEAR" = ANY(%L::bigint[])', p_years) END,
    CASE WHEN p_districts IS NOT NULL AND cardinality(p_districts) > 0 THEN format('"District_Name" = ANY(%L::text[])', p_districts) END,
    CASE WHEN p_crime_groups IS NOT NULL AND cardinality(p_crime_groups) > 0 THEN format('"CrimeGroup_Name" = ANY(%L::text[])', p_crime_groups) END,
    CASE WHEN p_fir_stages IS NOT NULL AND cardinality(p_fir_stages) > 0 THEN format('"FIR_Stage" = ANY(%L::text[])', p_fir_stages) END
  ), '');
$$;

CREATE OR REPLACE FUNCTION public._fir_exec(sql text) RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE r jsonb;
BEGIN
  EXECUTE 'SELECT COALESCE(jsonb_agg(t), ''[]''::jsonb) FROM (' || sql || ') t' INTO r;
  RETURN r;
END;
$$;

-- Convenience: WHERE fragment with prefix
CREATE OR REPLACE FUNCTION public._fir_wc(p_years bigint[], p_districts text[], p_crime_groups text[], p_fir_stages text[])
RETURNS text LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN public._fir_where(p_years,p_districts,p_crime_groups,p_fir_stages) <> ''
    THEN ' WHERE ' || public._fir_where(p_years,p_districts,p_crime_groups,p_fir_stages)
    ELSE '' END;
$$;

-- 1-5. KPI totals combined
CREATE OR REPLACE FUNCTION public.fir_kpi_totals(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT
      COUNT(*)::bigint AS total_firs,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims,
      COALESCE(SUM(%I),0)::bigint AS total_arrested,
      COALESCE(SUM("Conviction Count"),0)::bigint AS total_convictions,
      COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted
    FROM public.fir_details %s
  $f$, E'Arrested Count\tNo.', wc));
END; $$;

-- 6. By year
CREATE OR REPLACE FUNCTION public.fir_by_year(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_YEAR" AS year, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "FIR_YEAR" ORDER BY "FIR_YEAR"
  $f$, wc));
END; $$;

-- 7. By district
CREATE OR REPLACE FUNCTION public.fir_by_district(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "District_Name" AS district, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "District_Name" ORDER BY count DESC
  $f$, wc));
END; $$;

-- 8. By crime group
CREATE OR REPLACE FUNCTION public.fir_by_crime_group(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "CrimeGroup_Name" ORDER BY count DESC
  $f$, wc));
END; $$;

-- 9. By crime head (top 20)
CREATE OR REPLACE FUNCTION public.fir_by_crime_head(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "CrimeHead_Name" AS crime_head, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "CrimeHead_Name" ORDER BY count DESC LIMIT 20
  $f$, wc));
END; $$;

-- 10. By month
CREATE OR REPLACE FUNCTION public.fir_by_month(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_MONTH" AS month, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "FIR_MONTH" ORDER BY "FIR_MONTH"
  $f$, wc));
END; $$;

-- 11. By year + district
CREATE OR REPLACE FUNCTION public.fir_by_year_district(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_YEAR" AS year, "District_Name" AS district, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "FIR_YEAR","District_Name" ORDER BY "FIR_YEAR", count DESC
  $f$, wc));
END; $$;

-- 12. By year + crime group
CREATE OR REPLACE FUNCTION public.fir_by_year_crime_group(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_YEAR" AS year, "CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "FIR_YEAR","CrimeGroup_Name" ORDER BY "FIR_YEAR"
  $f$, wc));
END; $$;

-- 13. Victim demographics
CREATE OR REPLACE FUNCTION public.fir_victim_demographics(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT
      COALESCE(SUM("Male"),0)::bigint AS male_victims,
      COALESCE(SUM("Female"),0)::bigint AS female_victims,
      COALESCE(SUM("Boy"),0)::bigint AS boy_victims,
      COALESCE(SUM("Girl"),0)::bigint AS girl_victims,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims
    FROM public.fir_details %s
  $f$, wc));
END; $$;

-- 14. Demographics by crime group
CREATE OR REPLACE FUNCTION public.fir_victim_demographics_by_crime(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "CrimeGroup_Name" AS crime_group,
      COALESCE(SUM("Male"),0)::bigint AS male,
      COALESCE(SUM("Female"),0)::bigint AS female,
      COALESCE(SUM("Boy"),0)::bigint AS boy,
      COALESCE(SUM("Girl"),0)::bigint AS girl
    FROM public.fir_details %s
    GROUP BY "CrimeGroup_Name"
    ORDER BY (COALESCE(SUM("Male"),0)+COALESCE(SUM("Female"),0)+COALESCE(SUM("Boy"),0)+COALESCE(SUM("Girl"),0)) DESC
    LIMIT 15
  $f$, wc));
END; $$;

-- 15. Accused vs arrested
CREATE OR REPLACE FUNCTION public.fir_accused_vs_arrested(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT
      COALESCE(SUM("Accused Count"),0)::bigint AS total_accused,
      COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male,
      COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female,
      COALESCE(SUM(%I),0)::bigint AS total_arrested,
      COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS chargesheeted,
      COALESCE(SUM("Conviction Count"),0)::bigint AS convicted
    FROM public.fir_details %s
  $f$, E'Arrested Count\tNo.', wc));
END; $$;

-- 16. Top units
CREATE OR REPLACE FUNCTION public.fir_top_units(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL, p_limit int DEFAULT 25)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "UnitName" AS unit_name, "District_Name" AS district, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "UnitName","District_Name" ORDER BY count DESC LIMIT %s
  $f$, wc, p_limit));
END; $$;

-- 17. By complaint mode
CREATE OR REPLACE FUNCTION public.fir_by_complaint_mode(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "Complaint_Mode" AS complaint_mode, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "Complaint_Mode" ORDER BY count DESC
  $f$, wc));
END; $$;

-- 18. By FIR stage
CREATE OR REPLACE FUNCTION public.fir_by_fir_stage(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_Stage" AS fir_stage, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "FIR_Stage" ORDER BY count DESC
  $f$, wc));
END; $$;

-- 19. By place of offence
CREATE OR REPLACE FUNCTION public.fir_by_place(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "Place of Offence" AS place, COUNT(*)::bigint AS count
    FROM public.fir_details %s
    GROUP BY "Place of Offence" ORDER BY count DESC LIMIT 15
  $f$, wc));
END; $$;

-- 20. District deep dive
CREATE OR REPLACE FUNCTION public.fir_district_deep_dive(p_district text, p_years bigint[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years, ARRAY[p_district]::text[], p_crime_groups, p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_YEAR" AS year, "CrimeGroup_Name" AS crime_group, "CrimeHead_Name" AS crime_head,
      COUNT(*)::bigint AS fir_count,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS victims,
      COALESCE(SUM(%I),0)::bigint AS arrested,
      COALESCE(SUM("Conviction Count"),0)::bigint AS convicted
    FROM public.fir_details %s
    GROUP BY "FIR_YEAR","CrimeGroup_Name","CrimeHead_Name"
    ORDER BY "FIR_YEAR", fir_count DESC
  $f$, E'Arrested Count\tNo.', wc));
END; $$;

-- 21. Yearly trend
CREATE OR REPLACE FUNCTION public.fir_yearly_trend(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT "FIR_YEAR" AS year,
      COUNT(*)::bigint AS total_firs,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims,
      COALESCE(SUM(%I),0)::bigint AS total_arrested,
      COALESCE(SUM("Conviction Count"),0)::bigint AS total_convicted,
      COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted,
      COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male,
      COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female
    FROM public.fir_details %s
    GROUP BY "FIR_YEAR" ORDER BY "FIR_YEAR"
  $f$, E'Arrested Count\tNo.', wc));
END; $$;

-- 22. Filter options
CREATE OR REPLACE FUNCTION public.fir_filter_options()
RETURNS jsonb LANGUAGE sql STABLE SET search_path=public AS $$
  SELECT jsonb_build_object(
    'years', (SELECT COALESCE(jsonb_agg(y ORDER BY y),'[]'::jsonb) FROM (SELECT DISTINCT "FIR_YEAR" AS y FROM public.fir_details WHERE "FIR_YEAR" IS NOT NULL) s),
    'districts', (SELECT COALESCE(jsonb_agg(d ORDER BY d),'[]'::jsonb) FROM (SELECT DISTINCT "District_Name" AS d FROM public.fir_details WHERE "District_Name" IS NOT NULL) s),
    'crime_groups', (SELECT COALESCE(jsonb_agg(g ORDER BY g),'[]'::jsonb) FROM (SELECT DISTINCT "CrimeGroup_Name" AS g FROM public.fir_details WHERE "CrimeGroup_Name" IS NOT NULL) s),
    'fir_stages', (SELECT COALESCE(jsonb_agg(s ORDER BY s),'[]'::jsonb) FROM (SELECT DISTINCT "FIR_Stage" AS s FROM public.fir_details WHERE "FIR_Stage" IS NOT NULL) x),
    'complaint_modes', (SELECT COALESCE(jsonb_agg(c ORDER BY c),'[]'::jsonb) FROM (SELECT DISTINCT "Complaint_Mode" AS c FROM public.fir_details WHERE "Complaint_Mode" IS NOT NULL) x)
  );
$$;

-- Geo aggregates
CREATE OR REPLACE FUNCTION public.fir_geo_districts()
RETURNS jsonb LANGUAGE sql STABLE SET search_path=public AS $$
  SELECT COALESCE(jsonb_agg(t),'[]'::jsonb) FROM (
    SELECT "District_Name" AS district,
      AVG(NULLIF("Latitude",'')::float) AS lat,
      AVG(NULLIF("Longitude",'')::float) AS lng,
      COUNT(*)::bigint AS fir_count,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS victims
    FROM public.fir_details
    WHERE "Latitude" IS NOT NULL AND "Latitude" <> '' AND "Longitude" IS NOT NULL AND "Longitude" <> ''
    GROUP BY "District_Name"
  ) t;
$$;

CREATE OR REPLACE FUNCTION public.fir_geo_beats()
RETURNS jsonb LANGUAGE sql STABLE SET search_path=public AS $$
  SELECT COALESCE(jsonb_agg(t),'[]'::jsonb) FROM (
    SELECT "Beat_Name" AS beat, "UnitName" AS unit_name, "District_Name" AS district,
      AVG(NULLIF("Latitude",'')::float) AS lat,
      AVG(NULLIF("Longitude",'')::float) AS lng,
      COUNT(*)::bigint AS fir_count
    FROM public.fir_details
    WHERE "Latitude" IS NOT NULL AND "Latitude" <> '' AND "Longitude" IS NOT NULL AND "Longitude" <> ''
    GROUP BY "Beat_Name","UnitName","District_Name"
    ORDER BY fir_count DESC
    LIMIT 500
  ) t;
$$;

-- Grants
GRANT EXECUTE ON FUNCTION public.fir_kpi_totals(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_year(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_district(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_crime_group(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_crime_head(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_month(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_year_district(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_year_crime_group(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_victim_demographics(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_victim_demographics_by_crime(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_accused_vs_arrested(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_top_units(bigint[],text[],text[],text[],int) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_complaint_mode(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_fir_stage(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_by_place(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_district_deep_dive(text,bigint[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_yearly_trend(bigint[],text[],text[],text[]) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_filter_options() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_geo_districts() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fir_geo_beats() TO anon, authenticated;
