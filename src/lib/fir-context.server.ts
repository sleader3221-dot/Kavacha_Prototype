// Server-side smart context builder for the KA·CRIME IQ chatbot.
// Given a user message, run the relevant Supabase RPCs and build a compact
// JSON context blob the model can cite from.
import { createClient } from "@supabase/supabase-js";

const url = process.env.SUPABASE_URL!;
const key = process.env.SUPABASE_PUBLISHABLE_KEY!;

function client() {
  return createClient(url, key, {
    auth: { storage: undefined, persistSession: false, autoRefreshToken: false },
  });
}

type Filters = {
  years?: number[] | null;
  districts?: string[] | null;
  crime_groups?: string[] | null;
  fir_stages?: string[] | null;
};

function args(f: Filters) {
  return {
    p_years: f.years?.length ? f.years : null,
    p_districts: f.districts?.length ? f.districts : null,
    p_crime_groups: f.crime_groups?.length ? f.crime_groups : null,
    p_fir_stages: f.fir_stages?.length ? f.fir_stages : null,
  };
}

async function rpc<T = unknown>(fn: string, params: Record<string, unknown>): Promise<T | null> {
  const sb = client();
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const { data, error } = await (sb as any).rpc(fn, params);
  if (error) {
    console.error(`[fir-context] ${fn}`, error.message);
    return null;
  }
  return data as T;
}

const KEYWORDS = {
  district: /\b(district|bengaluru|bangalore|mysuru|mysore|mangaluru|belagavi|hubli|dharwad|kalaburagi|shivamogga|tumakuru|hassan|udupi|kolar|ballari|davangere|vijayapura|raichur|bidar|chitradurga|chikkamagaluru|chamarajanagar|kodagu|gadag|koppal|yadgir|haveri|bagalkote|uttara kannada|dakshina kannada|ramanagara|chikkaballapur|bengaluru rural|bengaluru city)\b/i,
  trend: /\b(trend|trending|over time|year|yearly|annual|202\d|201\d|growth|decline|increase|decrease)\b/i,
  victim: /\b(victim|gender|male|female|women|woman|boy|girl|child|children|kid)\b/i,
  justice: /\b(arrest|arrested|conviction|convict|chargesheet|charge sheet|justice|accused)\b/i,
  crime: /\b(crime|offence|offense|murder|theft|assault|rape|robbery|kidnap|fraud|cyber|violence)\b/i,
  unit: /\b(station|unit|thana|police station)\b/i,
  month: /\b(month|monthly|seasonal|season|january|february|march|april|may|june|july|august|september|october|november|december)\b/i,
  place: /\b(place|location|where|highway|home|street|public)\b/i,
  complaint: /\b(complaint|reported|reporting|filed|online|phone|written)\b/i,
} as const;

function truncate<T>(arr: T[] | null | undefined, n: number): T[] {
  if (!arr) return [];
  return arr.slice(0, n);
}

export async function buildContext(userMessage: string, filters: Filters = {}) {
  const msg = userMessage.toLowerCase();
  const a = args(filters);
  const tasks: Array<Promise<unknown>> = [];
  const out: Record<string, unknown> = {};

  // Always include totals + basic breakdowns
  tasks.push(rpc("fir_kpi_totals", a).then((d) => (out.kpi_totals = Array.isArray(d) ? d[0] : d)));
  tasks.push(rpc("fir_by_year", a).then((d) => (out.firs_by_year = d)));

  // District names (extract explicit match)
  const districtMatch = userMessage.match(KEYWORDS.district);
  if (districtMatch || KEYWORDS.district.test(msg)) {
    tasks.push(rpc("fir_by_district", a).then((d) => (out.top_districts = truncate(d as unknown[], 15))));
    if (districtMatch) {
      const dName = districtMatch[0];
      tasks.push(
        rpc("fir_district_deep_dive", {
          p_district: dName,
          p_years: a.p_years,
          p_crime_groups: a.p_crime_groups,
          p_fir_stages: a.p_fir_stages,
        }).then((d) => (out[`district_deep_dive_${dName}`] = truncate(d as unknown[], 40))),
      );
    }
  }

  if (KEYWORDS.trend.test(msg)) {
    tasks.push(rpc("fir_yearly_trend", a).then((d) => (out.yearly_trend = d)));
    tasks.push(rpc("fir_by_year_crime_group", a).then((d) => (out.year_x_crime_group = truncate(d as unknown[], 60))));
  }

  if (KEYWORDS.victim.test(msg)) {
    tasks.push(rpc("fir_victim_demographics", a).then((d) => (out.victim_demographics = Array.isArray(d) ? d[0] : d)));
    tasks.push(rpc("fir_victim_demographics_by_crime", a).then((d) => (out.victims_by_crime = d)));
  }

  if (KEYWORDS.justice.test(msg)) {
    tasks.push(rpc("fir_accused_vs_arrested", a).then((d) => (out.accused_vs_arrested = Array.isArray(d) ? d[0] : d)));
    tasks.push(rpc("fir_yearly_trend", a).then((d) => (out.yearly_trend = d)));
  }

  if (KEYWORDS.crime.test(msg)) {
    tasks.push(rpc("fir_by_crime_group", a).then((d) => (out.crime_groups = truncate(d as unknown[], 20))));
    tasks.push(rpc("fir_by_crime_head", a).then((d) => (out.crime_heads = d)));
  }

  if (KEYWORDS.unit.test(msg)) {
    tasks.push(rpc("fir_top_units", { ...a, p_limit: 25 }).then((d) => (out.top_units = d)));
  }

  if (KEYWORDS.month.test(msg)) {
    tasks.push(rpc("fir_by_month", a).then((d) => (out.firs_by_month = d)));
  }

  if (KEYWORDS.place.test(msg)) {
    tasks.push(rpc("fir_by_place", a).then((d) => (out.places_of_offence = d)));
  }

  if (KEYWORDS.complaint.test(msg)) {
    tasks.push(rpc("fir_by_complaint_mode", a).then((d) => (out.complaint_modes = d)));
  }

  // Fallback: if we only have the always-on data, add district + crime group summary
  if (tasks.length <= 2) {
    tasks.push(rpc("fir_by_district", a).then((d) => (out.top_districts = truncate(d as unknown[], 15))));
    tasks.push(rpc("fir_by_crime_group", a).then((d) => (out.crime_groups = truncate(d as unknown[], 15))));
  }

  await Promise.all(tasks);

  return {
    active_filters: filters,
    dataset_meta: {
      source: "Karnataka Police fir_details table",
      total_rows: 1_674_734,
      date_range: "2016-2024",
      note:
        'The "VICTIM COUNT" column is largely null/0 in this dataset. Male+Female+Boy+Girl in victim_demographics is the reliable victim total.',
    },
    data: out,
  };
}
