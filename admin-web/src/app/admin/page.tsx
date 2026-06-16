import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { getSupabaseServerClient } from "@/lib/supabase/server";
import type { ProviderReviewItem } from "@/features/provider-review/mock-data";

export default async function AdminDashboardPage() {
  const supabase = await getSupabaseServerClient();
  let totalUsers = 0, pendingProviders = 0, activeJobs = 0, totalRevenue = 0;
  let providers: ProviderReviewItem[] = [];

  if (supabase) {
    const [usersRes, providersCountRes, jobsRes, transactionsRes, providersRes] = await Promise.all([
      supabase.from("profiles").select("id", { count: "exact", head: true }),
      supabase.from("provider_profiles").select("id", { count: "exact", head: true }).eq("is_verified", false),
      supabase.from("jobs").select("id", { count: "exact", head: true }).in("status", ["pending", "in_progress"]),
      supabase.from("transactions").select("commission_amount").eq("payment_status", "success"),
      supabase.from("provider_profiles").select(`
        id,
        title,
        created_at,
        verification_status,
        is_verified,
        profiles:profile_id(full_name, city, district),
        categories:category_id(name)
      `).order("created_at", { ascending: false }).limit(10)
    ]);

    totalUsers = usersRes.count || 0;
    pendingProviders = providersCountRes.count || 0;
    activeJobs = jobsRes.count || 0;
    totalRevenue = transactionsRes.data?.reduce((sum, t) => sum + Number(t.commission_amount), 0) || 0;

    if (providersRes.data) {
      providers = providersRes.data.map((prov) => {
        const p = prov.profiles as unknown as Record<string, unknown> | undefined;
        const c = prov.categories as unknown as Record<string, unknown> | undefined;
        return {
          id: prov.id as string,
          fullName: (p?.full_name as string) || "Bilinmiyor",
          city: p?.city ? `${p.city}${p.district ? ` / ${p.district}` : ""}` : "",
          category: (c?.name as string) || "Diger",
          submittedAt: new Date(prov.created_at as string).toLocaleString("tr-TR"),
          verificationStatus: ((prov.verification_status as string) || "pending") as ProviderReviewItem["verificationStatus"],
          completionRate: 100,
          missingDocuments: 0,
        };
      });
    }
  }

  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Panele Hos Geldiniz"
          description="Operasyon, onay ve kalite kararlari icin hizli panel. Tum metrikler ve bekleyen isler burada."
          updatedAt="Simdi Guncellendi"
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Toplam Kullanici"
          value={String(totalUsers)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="6" cy="5" r="3" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M1 14c0-2.8 2.2-5 5-5 2.8 0 5 2.2 5 5" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Bekleyen Provider"
          value={String(pendingProviders)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Aktif Isler"
          value={String(activeJobs)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Aylik Ciro"
          value={new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(totalRevenue)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex items-center justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Onay Bekleyen Provider</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Inceleme ve karar bekleyen hizmet veren basvurulari.</p>
          </div>
        </div>
        <ProviderReviewTable providers={providers} />
      </Panel>
    </div>
  );
}
