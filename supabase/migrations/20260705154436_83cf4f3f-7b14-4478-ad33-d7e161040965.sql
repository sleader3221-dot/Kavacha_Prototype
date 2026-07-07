
-- Raise anon timeout for filtered queries
ALTER ROLE anon SET statement_timeout = '20s';
ALTER ROLE authenticated SET statement_timeout = '20s';

-- Materialized views (unfiltered aggregates)
DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_totals CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_totals AS
SELECT
  COUNT(*)::bigint AS total_firs,
  COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims,
  COALESCE(SUM("Arrested Count	No."),0)::bigint AS total_arrested,
  COALESCE(SUM("Conviction Count"),0)::bigint AS total_convictions,
  COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted,
  COALESCE(SUM("Accused Count"),0)::bigint AS total_accused,
  COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male,
  COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female,
  COALESCE(SUM("Male"),0)::bigint AS male_victims,
  COALESCE(SUM("Female"),0)::bigint AS female_victims,
  COALESCE(SUM("Boy"),0)::bigint AS boy_victims,
  COALESCE(SUM("Girl"),0)::bigint AS girl_victims
FROM public.fir_details;

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_year CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_year AS
SELECT "FIR_YEAR" AS year, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "FIR_YEAR";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_district CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_district AS
SELECT "District_Name" AS district, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "District_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_crime_group CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_crime_group AS
SELECT "CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "CrimeGroup_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_crime_head CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_crime_head AS
SELECT "CrimeHead_Name" AS crime_head, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "CrimeHead_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_month CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_month AS
SELECT "FIR_MONTH" AS month, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "FIR_MONTH";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_year_district CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_year_district AS
SELECT "FIR_YEAR" AS year, "District_Name" AS district, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "FIR_YEAR","District_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_by_year_crime_group CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_by_year_crime_group AS
SELECT "FIR_YEAR" AS year, "CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "FIR_YEAR","CrimeGroup_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_victim_by_crime CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_victim_by_crime AS
SELECT "CrimeGroup_Name" AS crime_group,
  COALESCE(SUM("Male"),0)::bigint AS male,
  COALESCE(SUM("Female"),0)::bigint AS female,
  COALESCE(SUM("Boy"),0)::bigint AS boy,
  COALESCE(SUM("Girl"),0)::bigint AS girl
FROM public.fir_details GROUP BY "CrimeGroup_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_top_units CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_top_units AS
SELECT "UnitName" AS unit_name, "District_Name" AS district, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "UnitName","District_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_complaint_mode CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_complaint_mode AS
SELECT "Complaint_Mode" AS complaint_mode, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "Complaint_Mode";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_fir_stage CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_fir_stage AS
SELECT "FIR_Stage" AS fir_stage, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "FIR_Stage";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_place CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_place AS
SELECT "Place of Offence" AS place, COUNT(*)::bigint AS count
FROM public.fir_details GROUP BY "Place of Offence";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_yearly_trend CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_yearly_trend AS
SELECT "FIR_YEAR" AS year,
  COUNT(*)::bigint AS total_firs,
  COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims,
  COALESCE(SUM("Arrested Count	No."),0)::bigint AS total_arrested,
  COALESCE(SUM("Conviction Count"),0)::bigint AS total_convicted,
  COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted,
  COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male,
  COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female
FROM public.fir_details GROUP BY "FIR_YEAR";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_geo_districts CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_geo_districts AS
SELECT "District_Name" AS district,
  AVG(NULLIF("Latitude",'')::float) AS lat,
  AVG(NULLIF("Longitude",'')::float) AS lng,
  COUNT(*)::bigint AS fir_count,
  COALESCE(SUM("VICTIM COUNT"),0)::bigint AS victims
FROM public.fir_details
WHERE "Latitude" IS NOT NULL AND "Latitude" <> '' AND "Longitude" IS NOT NULL AND "Longitude" <> ''
GROUP BY "District_Name";

DROP MATERIALIZED VIEW IF EXISTS public.fir_mv_filter_options CASCADE;
CREATE MATERIALIZED VIEW public.fir_mv_filter_options AS
SELECT
  (SELECT COALESCE(jsonb_agg(y ORDER BY y),'[]'::jsonb) FROM (SELECT DISTINCT "FIR_YEAR" AS y FROM public.fir_details WHERE "FIR_YEAR" IS NOT NULL) s) AS years,
  (SELECT COALESCE(jsonb_agg(d ORDER BY d),'[]'::jsonb) FROM (SELECT DISTINCT "District_Name" AS d FROM public.fir_details WHERE "District_Name" IS NOT NULL) s) AS districts,
  (SELECT COALESCE(jsonb_agg(g ORDER BY g),'[]'::jsonb) FROM (SELECT DISTINCT "CrimeGroup_Name" AS g FROM public.fir_details WHERE "CrimeGroup_Name" IS NOT NULL) s) AS crime_groups,
  (SELECT COALESCE(jsonb_agg(s ORDER BY s),'[]'::jsonb) FROM (SELECT DISTINCT "FIR_Stage" AS s FROM public.fir_details WHERE "FIR_Stage" IS NOT NULL) x) AS fir_stages,
  (SELECT COALESCE(jsonb_agg(c ORDER BY c),'[]'::jsonb) FROM (SELECT DISTINCT "Complaint_Mode" AS c FROM public.fir_details WHERE "Complaint_Mode" IS NOT NULL) x) AS complaint_modes;

GRANT SELECT ON public.fir_mv_totals, public.fir_mv_by_year, public.fir_mv_by_district,
  public.fir_mv_by_crime_group, public.fir_mv_by_crime_head, public.fir_mv_by_month,
  public.fir_mv_by_year_district, public.fir_mv_by_year_crime_group,
  public.fir_mv_victim_by_crime, public.fir_mv_top_units, public.fir_mv_complaint_mode,
  public.fir_mv_fir_stage, public.fir_mv_place, public.fir_mv_yearly_trend,
  public.fir_mv_geo_districts, public.fir_mv_filter_options
TO anon, authenticated;

-- Rewrite functions to use MVs when no filters supplied
CREATE OR REPLACE FUNCTION public.fir_kpi_totals(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT jsonb_build_array(jsonb_build_object(
      'total_firs',total_firs,'total_victims',total_victims,'total_arrested',total_arrested,
      'total_convictions',total_convictions,'total_chargesheeted',total_chargesheeted)) FROM public.fir_mv_totals);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$
    SELECT COUNT(*)::bigint AS total_firs,
      COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims,
      COALESCE(SUM(%I),0)::bigint AS total_arrested,
      COALESCE(SUM("Conviction Count"),0)::bigint AS total_convictions,
      COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted
    FROM public.fir_details %s
  $f$, E'Arrested Count\tNo.', wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_year(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(t ORDER BY t->>'year'),'[]'::jsonb) FROM (SELECT jsonb_build_object('year',year,'count',count) t FROM public.fir_mv_by_year) x);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_YEAR" AS year, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "FIR_YEAR" ORDER BY "FIR_YEAR"$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_district(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('district',district,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM public.fir_mv_by_district);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "District_Name" AS district, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "District_Name" ORDER BY count DESC$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_crime_group(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('crime_group',crime_group,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM public.fir_mv_by_crime_group);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "CrimeGroup_Name" ORDER BY count DESC$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_crime_head(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('crime_head',crime_head,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM (SELECT * FROM public.fir_mv_by_crime_head ORDER BY count DESC LIMIT 20) x);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "CrimeHead_Name" AS crime_head, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "CrimeHead_Name" ORDER BY count DESC LIMIT 20$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_month(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('month',month,'count',count) ORDER BY month),'[]'::jsonb) FROM public.fir_mv_by_month);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_MONTH" AS month, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "FIR_MONTH" ORDER BY "FIR_MONTH"$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_year_district(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('year',year,'district',district,'count',count)),'[]'::jsonb) FROM public.fir_mv_by_year_district);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_YEAR" AS year,"District_Name" AS district, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "FIR_YEAR","District_Name" ORDER BY "FIR_YEAR", count DESC$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_year_crime_group(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('year',year,'crime_group',crime_group,'count',count)),'[]'::jsonb) FROM public.fir_mv_by_year_crime_group);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_YEAR" AS year,"CrimeGroup_Name" AS crime_group, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "FIR_YEAR","CrimeGroup_Name" ORDER BY "FIR_YEAR"$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_victim_demographics(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT jsonb_build_array(jsonb_build_object(
      'male_victims',male_victims,'female_victims',female_victims,'boy_victims',boy_victims,'girl_victims',girl_victims,'total_victims',total_victims)) FROM public.fir_mv_totals);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT COALESCE(SUM("Male"),0)::bigint AS male_victims, COALESCE(SUM("Female"),0)::bigint AS female_victims, COALESCE(SUM("Boy"),0)::bigint AS boy_victims, COALESCE(SUM("Girl"),0)::bigint AS girl_victims, COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims FROM public.fir_details %s$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_victim_demographics_by_crime(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('crime_group',crime_group,'male',male,'female',female,'boy',boy,'girl',girl) ORDER BY (male+female+boy+girl) DESC),'[]'::jsonb) FROM (SELECT * FROM public.fir_mv_victim_by_crime ORDER BY (male+female+boy+girl) DESC LIMIT 15) x);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "CrimeGroup_Name" AS crime_group, COALESCE(SUM("Male"),0)::bigint AS male, COALESCE(SUM("Female"),0)::bigint AS female, COALESCE(SUM("Boy"),0)::bigint AS boy, COALESCE(SUM("Girl"),0)::bigint AS girl FROM public.fir_details %s GROUP BY "CrimeGroup_Name" ORDER BY (COALESCE(SUM("Male"),0)+COALESCE(SUM("Female"),0)+COALESCE(SUM("Boy"),0)+COALESCE(SUM("Girl"),0)) DESC LIMIT 15$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_accused_vs_arrested(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT jsonb_build_array(jsonb_build_object(
      'total_accused',total_accused,'arrested_male',arrested_male,'arrested_female',arrested_female,
      'total_arrested',total_arrested,'chargesheeted',total_chargesheeted,'convicted',total_convictions)) FROM public.fir_mv_totals);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT COALESCE(SUM("Accused Count"),0)::bigint AS total_accused, COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male, COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female, COALESCE(SUM(%I),0)::bigint AS total_arrested, COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS chargesheeted, COALESCE(SUM("Conviction Count"),0)::bigint AS convicted FROM public.fir_details %s$f$, E'Arrested Count\tNo.', wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_top_units(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL, p_limit int DEFAULT 25)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('unit_name',unit_name,'district',district,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM (SELECT * FROM public.fir_mv_top_units ORDER BY count DESC LIMIT p_limit) x);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "UnitName" AS unit_name,"District_Name" AS district, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "UnitName","District_Name" ORDER BY count DESC LIMIT %s$f$, wc, p_limit));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_complaint_mode(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('complaint_mode',complaint_mode,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM public.fir_mv_complaint_mode);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "Complaint_Mode" AS complaint_mode, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "Complaint_Mode" ORDER BY count DESC$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_fir_stage(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('fir_stage',fir_stage,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM public.fir_mv_fir_stage);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_Stage" AS fir_stage, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "FIR_Stage" ORDER BY count DESC$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_by_place(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('place',place,'count',count) ORDER BY count DESC),'[]'::jsonb) FROM (SELECT * FROM public.fir_mv_place ORDER BY count DESC LIMIT 15) x);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "Place of Offence" AS place, COUNT(*)::bigint AS count FROM public.fir_details %s GROUP BY "Place of Offence" ORDER BY count DESC LIMIT 15$f$, wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_yearly_trend(p_years bigint[] DEFAULT NULL, p_districts text[] DEFAULT NULL, p_crime_groups text[] DEFAULT NULL, p_fir_stages text[] DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=public AS $$
DECLARE wc text; BEGIN
  IF p_years IS NULL AND p_districts IS NULL AND p_crime_groups IS NULL AND p_fir_stages IS NULL THEN
    RETURN (SELECT COALESCE(jsonb_agg(jsonb_build_object('year',year,'total_firs',total_firs,'total_victims',total_victims,'total_arrested',total_arrested,'total_convicted',total_convicted,'total_chargesheeted',total_chargesheeted,'arrested_male',arrested_male,'arrested_female',arrested_female) ORDER BY year),'[]'::jsonb) FROM public.fir_mv_yearly_trend);
  END IF;
  wc := public._fir_wc(p_years,p_districts,p_crime_groups,p_fir_stages);
  RETURN public._fir_exec(format($f$SELECT "FIR_YEAR" AS year, COUNT(*)::bigint AS total_firs, COALESCE(SUM("VICTIM COUNT"),0)::bigint AS total_victims, COALESCE(SUM(%I),0)::bigint AS total_arrested, COALESCE(SUM("Conviction Count"),0)::bigint AS total_convicted, COALESCE(SUM("Accused_ChargeSheeted Count"),0)::bigint AS total_chargesheeted, COALESCE(SUM("Arrested Male"),0)::bigint AS arrested_male, COALESCE(SUM("Arrested Female"),0)::bigint AS arrested_female FROM public.fir_details %s GROUP BY "FIR_YEAR" ORDER BY "FIR_YEAR"$f$, E'Arrested Count\tNo.', wc));
END; $$;

CREATE OR REPLACE FUNCTION public.fir_geo_districts()
RETURNS jsonb LANGUAGE sql STABLE SET search_path=public AS $$
  SELECT COALESCE(jsonb_agg(jsonb_build_object('district',district,'lat',lat,'lng',lng,'fir_count',fir_count,'victims',victims)),'[]'::jsonb) FROM public.fir_mv_geo_districts;
$$;

CREATE OR REPLACE FUNCTION public.fir_filter_options()
RETURNS jsonb LANGUAGE sql STABLE SET search_path=public AS $$
  SELECT jsonb_build_object('years',years,'districts',districts,'crime_groups',crime_groups,'fir_stages',fir_stages,'complaint_modes',complaint_modes) FROM public.fir_mv_filter_options;
$$;
