import { createFileRoute, Outlet, useNavigate } from "@tanstack/react-router";
import { useEffect } from "react";
import Sidebar from "@/components/ksp/Sidebar";
import TopNav from "@/components/ksp/TopNav";
import { useAuth } from "@/context/AuthContext";

export const Route = createFileRoute("/_app")({
  component: ProtectedLayout,
});

function ProtectedLayout() {
  const { user, hydrated } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    if (hydrated && !user) {
      navigate({ to: "/login", replace: true });
    }
  }, [hydrated, user, navigate]);

  if (!hydrated) {
    return (
      <div className="min-h-screen flex items-center justify-center text-xs font-mono text-slate-400">
        Initializing secure session…
      </div>
    );
  }

  if (!user) return null;

  return (
    <div className="flex h-screen w-screen overflow-hidden bg-transparent">
      <Sidebar />
      <div className="flex-1 flex flex-col min-w-0">
        <TopNav />
        <main className="flex-1 overflow-hidden bg-slate-50">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
