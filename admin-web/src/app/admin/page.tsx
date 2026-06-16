import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { getDashboardStats, getDashboardProviders } from "@/lib/data/dashboard";

export default async function AdminDashboardPage() {
  const {
    totalUsers, pendingProviders, activeJobs, totalCommission,
    newUsersThisMonth, completedJobsThisMonth, jobBreakdown, categoryDistribution,
  } = await getDashboardStats();
  const providers = await getDashboardProviders();

  const formatNum = (n: number) => new Intl.NumberFormat("tr-TR").format(n);
  const formatTRY = (n: number) =>
    new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(n);

  const maxCat = categoryDistribution[0]?.count || 1;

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
          value={formatNum(totalUsers)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="6" cy="5" r="3" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M1 14c0-2.8 2.2-5 5-5 2.8 0 5 2.2 5 5" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
          trend={newUsersThisMonth > 0 ? { value: `+${newUsersThisMonth} bu ay`, direction: "up" } : undefined}
        />
        <StatCard
          label="Inceleme Bekleyen"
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
          trend={{ value: `${completedJobsThisMonth} tamamlandi bu ay`, direction: "up" }}
        />
        <StatCard
          label="Toplam Komisyon"
          value={formatTRY(totalCommission)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
      </div>

      <div className="grid gap-4 xl:grid-cols-2">
        {/* Is durum dagilimi */}
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Is Durum Dagilimi</h3>
          <div className="mt-5 space-y-3">
            <BarRow label="Beklemede" count={jobBreakdown.pending} total={jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled} color="var(--color-warning)" />
            <BarRow label="Devam Ediyor" count={jobBreakdown.inProgress} total={jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled} color="var(--color-brand)" />
            <BarRow label="Tamamlandi" count={jobBreakdown.completed} total={jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled} color="var(--color-success)" />
            <BarRow label="Iptal" count={jobBreakdown.cancelled} total={jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled} color="var(--color-danger)" />
          </div>
          <div className="mt-4 flex gap-4 text-xs text-[var(--color-copy)]">
            <span>Toplam: {jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled} is</span>
          </div>
        </Panel>

        {/* Kategori dagilimi */}
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Kategori Bazli Isler</h3>
          {categoryDistribution.length > 0 ? (
            <div className="mt-5 space-y-3">
              {categoryDistribution.map((cat) => {
                const pct = maxCat > 0 ? (cat.count / maxCat) * 100 : 0;
                return (
                  <div key={cat.name} className="flex items-center gap-3">
                    <span className="w-28 flex-shrink-0 truncate text-sm text-[var(--color-copy)]">{cat.name}</span>
                    <div className="h-2 flex-1 overflow-hidden rounded-full bg-[var(--color-line)]">
                      <div
                        className="h-full rounded-full bg-[var(--color-brand)] transition-all"
                        style={{ width: `${pct}%` }}
                      />
                    </div>
                    <span className="w-8 flex-shrink-0 text-right text-xs font-medium text-[var(--color-ink)]">{cat.count}</span>
                  </div>
                );
              })}
            </div>
          ) : (
            <p className="mt-5 text-sm text-[var(--color-copy)]">Henuz veri yok.</p>
          )}
        </Panel>
      </div>

      {/* Onay bekleyen provider tablosu */}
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

function BarRow({ label, count, total, color }: { label: string; count: number; total: number; color: string }) {
  const pct = total > 0 ? (count / total) * 100 : 0;
  return (
    <div className="flex items-center gap-3">
      <span className="w-24 flex-shrink-0 text-sm text-[var(--color-copy)]">{label}</span>
      <div className="h-2 flex-1 overflow-hidden rounded-full bg-[var(--color-line)]">
        <div
          className="h-full rounded-full transition-all"
          style={{ width: `${pct}%`, backgroundColor: color }}
        />
      </div>
      <span className="w-8 flex-shrink-0 text-right text-xs font-medium text-[var(--color-ink)]">{count}</span>
      <span className="w-10 flex-shrink-0 text-right text-xs text-[var(--color-copy)]">%{Math.round(pct)}</span>
    </div>
  );
}
