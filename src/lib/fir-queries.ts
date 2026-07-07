import { supabase } from "@/integrations/supabase/client";

export type FirFilters = {
  years?: number[];
  districts?: string[];
  crimeGroups?: string[];
  firStages?: string[];
};

function args(f: FirFilters = {}) {
  return {
    p_years: f.years && f.years.length ? f.years : null,
    p_districts: f.districts && f.districts.length ? f.districts : null,
    p_crime_groups: f.crimeGroups && f.crimeGroups.length ? f.crimeGroups : null,
    p_fir_stages: f.firStages && f.firStages.length ? f.firStages : null,
  };
}

async function rpc<T = unknown>(fn: string, params: Record<string, unknown> = {}): Promise<T> {
  // Using generic string cast because these RPCs aren't in the generated types file yet.
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const { data, error } = await (supabase as any).rpc(fn, params);
  if (error) throw new Error(`${fn}: ${error.message}`);
  return data as T;
}

// KPI totals (queries 1-5)
export type KpiTotals = {
  total_firs: number;
  total_victims: number;
  total_arrested: number;
  total_convictions: number;
  total_chargesheeted: number;
};
export const getKpiTotals = async (f?: FirFilters): Promise<KpiTotals> => {
  const rows = await rpc<KpiTotals[]>("fir_kpi_totals", args(f));
  return rows[0] ?? { total_firs: 0, total_victims: 0, total_arrested: 0, total_convictions: 0, total_chargesheeted: 0 };
};
export const getTotalFIRs = async (f?: FirFilters) => (await getKpiTotals(f)).total_firs;
export const getTotalVictims = async (f?: FirFilters) => (await getKpiTotals(f)).total_victims;
export const getTotalArrested = async (f?: FirFilters) => (await getKpiTotals(f)).total_arrested;
export const getTotalConvictions = async (f?: FirFilters) => (await getKpiTotals(f)).total_convictions;
export const getTotalChargesheeted = async (f?: FirFilters) => (await getKpiTotals(f)).total_chargesheeted;

// 6-21
export const getFIRsByYear = (f?: FirFilters) =>
  rpc<Array<{ year: number; count: number }>>("fir_by_year", args(f));
export const getFIRsByDistrict = (f?: FirFilters) =>
  rpc<Array<{ district: string; count: number }>>("fir_by_district", args(f));
export const getFIRsByCrimeGroup = (f?: FirFilters) =>
  rpc<Array<{ crime_group: string; count: number }>>("fir_by_crime_group", args(f));
export const getFIRsByCrimeHead = (f?: FirFilters) =>
  rpc<Array<{ crime_head: string; count: number }>>("fir_by_crime_head", args(f));
export const getFIRsByMonth = (f?: FirFilters) =>
  rpc<Array<{ month: number; count: number }>>("fir_by_month", args(f));
export const getFIRsByYearAndDistrict = (f?: FirFilters) =>
  rpc<Array<{ year: number; district: string; count: number }>>("fir_by_year_district", args(f));
export const getFIRsByYearAndCrimeGroup = (f?: FirFilters) =>
  rpc<Array<{ year: number; crime_group: string; count: number }>>("fir_by_year_crime_group", args(f));

export type VictimDemographics = {
  male_victims: number; female_victims: number; boy_victims: number; girl_victims: number; total_victims: number;
};
export const getVictimDemographics = async (f?: FirFilters): Promise<VictimDemographics> => {
  const rows = await rpc<VictimDemographics[]>("fir_victim_demographics", args(f));
  return rows[0] ?? { male_victims: 0, female_victims: 0, boy_victims: 0, girl_victims: 0, total_victims: 0 };
};
export const getVictimDemographicsByCrime = (f?: FirFilters) =>
  rpc<Array<{ crime_group: string; male: number; female: number; boy: number; girl: number }>>(
    "fir_victim_demographics_by_crime", args(f),
  );

export type AccusedVsArrested = {
  total_accused: number; arrested_male: number; arrested_female: number;
  total_arrested: number; chargesheeted: number; convicted: number;
};
export const getAccusedVsArrested = async (f?: FirFilters): Promise<AccusedVsArrested> => {
  const rows = await rpc<AccusedVsArrested[]>("fir_accused_vs_arrested", args(f));
  return rows[0] ?? { total_accused: 0, arrested_male: 0, arrested_female: 0, total_arrested: 0, chargesheeted: 0, convicted: 0 };
};

export const getTopUnits = (f?: FirFilters, limit = 25) =>
  rpc<Array<{ unit_name: string; district: string; count: number }>>(
    "fir_top_units", { ...args(f), p_limit: limit },
  );
export const getCrimeByComplaintMode = (f?: FirFilters) =>
  rpc<Array<{ complaint_mode: string; count: number }>>("fir_by_complaint_mode", args(f));
export const getCrimeByFIRStage = (f?: FirFilters) =>
  rpc<Array<{ fir_stage: string; count: number }>>("fir_by_fir_stage", args(f));
export const getCrimeByPlaceOfOffence = (f?: FirFilters) =>
  rpc<Array<{ place: string; count: number }>>("fir_by_place", args(f));

export const getDistrictDeepDive = (district: string, f?: FirFilters) =>
  rpc<Array<{ year: number; crime_group: string; crime_head: string; fir_count: number; victims: number; arrested: number; convicted: number }>>(
    "fir_district_deep_dive",
    {
      p_district: district,
      p_years: f?.years && f.years.length ? f.years : null,
      p_crime_groups: f?.crimeGroups && f.crimeGroups.length ? f.crimeGroups : null,
      p_fir_stages: f?.firStages && f.firStages.length ? f.firStages : null,
    },
  );

export type YearlyTrendRow = {
  year: number; total_firs: number; total_victims: number; total_arrested: number;
  total_convicted: number; total_chargesheeted: number; arrested_male: number; arrested_female: number;
};
export const getYearlyTrend = (f?: FirFilters) =>
  rpc<YearlyTrendRow[]>("fir_yearly_trend", args(f));

// 22. Filter options
export type FilterOptions = {
  years: number[];
  districts: string[];
  crime_groups: string[];
  fir_stages: string[];
  complaint_modes: string[];
};
export const getFilterOptions = () => rpc<FilterOptions>("fir_filter_options");

// Geo
export const getGeoDistricts = () =>
  rpc<Array<{ district: string; lat: number; lng: number; fir_count: number; victims: number }>>(
    "fir_geo_districts",
  );
export const getGeoBeats = () =>
  rpc<Array<{ beat: string; unit_name: string; district: string; lat: number; lng: number; fir_count: number }>>(
    "fir_geo_beats",
  );
