import { createFileRoute } from "@tanstack/react-router";
import { useQuery } from "@tanstack/react-query";
import {
  ShieldCheck,
  Activity,
  TrendingUp,
  Users,
  Gavel,
  FileText,
  AlertTriangle,
} from "lucide-react";
import {
  ResponsiveContainer,
  AreaChart,
  Area,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid,
  BarChart,
  Bar,
  Cell,
} from "recharts";
import { useAuth } from "@/context/AuthContext";
import { useFilters } from "@/lib/filters-store";
import {
  getKpiTotals,
  getYearlyTrend,
  getFIRsByDistrict,
  getFIRsByCrimeGroup,
} from "@/lib/fir-queries";
import { GlobalFilters } from "@/components/ksp/GlobalFilters";

export const Route = createFileRoute("/_app/")({
  component: Dashboard,
});

const KPI_COLORS = ["#008DDA", "#41C9E2", "#ACE2E1", "#FFA33C", "#e11d48", "#7c3aed"];
const CHART_COLORS = ["#008DDA", "#41C9E2", "#FFA33C", "#e11d48", "#7c3aed", "#10b981", "#f59e0b"];

function Dashboard() {
  const { user } = useAuth();
  const filters = useFilters();
  const f = { years: filters.years, districts: filters.districts, crimeGroups: filters.crimeGroups, firStages: filters.firStages };

  const kpi = useQuery({ queryKey: ["kpi", f], queryFn: () => getKpiTotals(f) });
  const trend = useQuery({ queryKey: ["yearly", f], queryFn: () => getYearlyTrend(f) });
  const byDistrict = useQuery({ queryKey: ["byDistrict", f], queryFn: () => getFIRsByDistrict(f) });
  const byGroup = useQuery({ queryKey: ["byGroup", f], queryFn: () => getFIRsByCrimeGroup(f) });

  const stats = [
    { key: "Total FIRs", val: kpi.data?.total_firs, icon: FileText, color: KPI_COLORS[0] },
    { key: "Victims", val: kpi.data?.total_victims, icon: Users, color: KPI_COLORS[1] },
    { key: "Arrested", val: kpi.data?.total_arrested, icon: ShieldCheck, color: KPI_COLORS[3] },
    { key: "Chargesheeted", val: kpi.data?.total_chargesheeted, icon: Gavel, color: KPI_COLORS[5] },
    { key: "Convictions", val: kpi.data?.total_convictions, icon: TrendingUp, color: KPI_COLORS[2] },
    { key: "Alerts (AI)", val: 348, icon: AlertTriangle, color: KPI_COLORS[4] },
  ];

  return (
    <div className="p-6 md:p-8 space-y-6 overflow-y-auto h-[calc(100vh-4rem)]">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">
            National Intelligence Console
          </h1>
          <p className="text-xs text-slate-600 mt-1">
            Live crime telemetry ·{" "}
            <span className="font-mono text-blue-600 bg-blue-50 px-1.5 py-0.5 rounded border border-blue-100 font-semibold">
              {user?.role} Workspace
            </span>
          </p>
        </div>
        <div className="flex items-center gap-2 bg-white px-3 py-1.5 rounded-lg border border-slate-200 shadow-sm text-xs font-mono">
          <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
          Supabase Node Live · {kpi.data?.total_firs?.toLocaleString() ?? "…"} records
        </div>
      </div>

      <GlobalFilters />

      <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
        {stats.map(({ key, val, icon: Icon, color }) => (
          <div
            key={key}
            className="bg-white border border-slate-200 rounded-xl shadow-sm p-4 relative overflow-hidden group hover:shadow-md transition-shadow"
          >
            <div className="absolute top-0 left-0 w-1 h-full" style={{ background: color }} />
            <div className="flex items-start justify-between">
              <span className="block text-[10px] uppercase font-bold text-slate-600 tracking-wider font-mono">
                {key}
              </span>
              <Icon className="h-4 w-4" style={{ color }} />
            </div>
            <span className="block text-2xl font-extrabold text-slate-900 mt-2 font-mono tracking-tight">
              {kpi.isLoading ? "…" : val?.toLocaleString() ?? "0"}
            </span>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5 lg:col-span-2">
          <div className="flex items-center gap-2 border-b border-slate-100 pb-3 mb-4 font-semibold text-slate-800 text-xs uppercase tracking-wider font-mono">
            <Activity className="h-4 w-4 text-[#008DDA]" /> Yearly FIR Trend
          </div>
          <div className="h-72">
            <ResponsiveContainer>
              <AreaChart data={trend.data ?? []}>
                <defs>
                  <linearGradient id="firG" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0%" stopColor="#008DDA" stopOpacity={0.5} />
                    <stop offset="100%" stopColor="#008DDA" stopOpacity={0} />
                  </linearGradient>
                  <linearGradient id="arrG" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0%" stopColor="#FFA33C" stopOpacity={0.4} />
                    <stop offset="100%" stopColor="#FFA33C" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#eef2f7" />
                <XAxis dataKey="year" tick={{ fontSize: 11 }} />
                <YAxis tick={{ fontSize: 11 }} />
                <Tooltip contentStyle={{ fontSize: 12, borderRadius: 8 }} />
                <Area type="monotone" dataKey="total_firs" stroke="#008DDA" strokeWidth={2} fill="url(#firG)" name="FIRs" />
                <Area type="monotone" dataKey="total_arrested" stroke="#FFA33C" strokeWidth={2} fill="url(#arrG)" name="Arrested" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
          <div className="flex items-center gap-2 border-b border-slate-100 pb-3 mb-4 font-semibold text-slate-800 text-xs uppercase tracking-wider font-mono">
            <ShieldCheck className="h-4 w-4 text-rose-500" /> Top Crime Groups
          </div>
          <div className="h-72">
            <ResponsiveContainer>
              <BarChart data={(byGroup.data ?? []).slice(0, 7)} layout="vertical" margin={{ left: 10 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#eef2f7" />
                <XAxis type="number" tick={{ fontSize: 10 }} />
                <YAxis type="category" dataKey="crime_group" width={110} tick={{ fontSize: 10 }} />
                <Tooltip contentStyle={{ fontSize: 12, borderRadius: 8 }} />
                <Bar dataKey="count" radius={[0, 6, 6, 0]}>
                  {(byGroup.data ?? []).slice(0, 7).map((_, i) => (
                    <Cell key={i} fill={CHART_COLORS[i % CHART_COLORS.length]} />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
        <div className="flex items-center gap-2 border-b border-slate-100 pb-3 mb-4 font-semibold text-slate-800 text-xs uppercase tracking-wider font-mono">
          <Activity className="h-4 w-4 text-[#008DDA]" /> FIRs per District (Top 15)
        </div>
        <div className="h-80">
          <ResponsiveContainer>
            <BarChart data={(byDistrict.data ?? []).slice(0, 15)}>
              <CartesianGrid strokeDasharray="3 3" stroke="#eef2f7" />
              <XAxis dataKey="district" tick={{ fontSize: 10 }} angle={-30} textAnchor="end" interval={0} height={70} />
              <YAxis tick={{ fontSize: 11 }} />
              <Tooltip contentStyle={{ fontSize: 12, borderRadius: 8 }} />
              <Bar dataKey="count" radius={[6, 6, 0, 0]}>
                {(byDistrict.data ?? []).slice(0, 15).map((_, i) => (
                  <Cell key={i} fill={CHART_COLORS[i % CHART_COLORS.length]} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  );
}
