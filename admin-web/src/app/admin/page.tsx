import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { getDashboardStats, getDashboardProviders, type ActivityItem } from "@/lib/data/dashboard";

export default async function AdminDashboardPage() {
  const {
    totalUsers, pendingProviders, activeJobs, totalCommission,
    newUsersThisMonth, completedJobsThisMonth, jobBreakdown, categoryDistribution,
    onboardingFunnel, todaySummary, recentActivity,
  } = await getDashboardStats();
  const providers = await getDashboardProviders();

  const formatNum = (n: number) => new Intl.NumberFormat("tr-TR").format(n);
  const formatTRY = (n: number) =>
    new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(n);

  const jobTotal = jobBreakdown.pending + jobBreakdown.inProgress + jobBreakdown.completed + jobBreakdown.cancelled;
  const maxCat = categoryDistribution[0]?.count || 1;
  const funnelMax = Math.max(onboardingFunnel.pending, onboardingFunnel.needsRevision, onboardingFunnel.approved, onboardingFunnel.rejected, 1);

  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Panele Hos Geldiniz"
          description="Operasyon, onay ve kalite kararlari icin hizli panel. Tum metrikler ve bekleyen isler burada."
          updatedAt="Simdi Guncellendi"
        />
      </Panel>

      {/* Stat cards */}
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

      {/* Bugunun ozeti */}
      <Panel className="p-6">
        <h3 className="text-xl font-semibold tracking-tight">Bugunun Ozeti</h3>
        <div className="mt-5 grid gap-3 sm:grid-cols-3">
          <TodayCard
            label="Yeni Is"
            count={todaySummary.jobsCreated}
            color="var(--color-brand)"
            icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="currentColor" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/></svg>}
          />
          <TodayCard
            label="Teklif"
            count={todaySummary.offersMade}
            color="var(--color-warning)"
            icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 4h10l-2 6H5L3 4z" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/><circle cx="6" cy="13" r="1.5" stroke="currentColor" strokeWidth="1.5"/><circle cx="11" cy="13" r="1.5" stroke="currentColor" strokeWidth="1.5"/></svg>}
          />
          <TodayCard
            label="Randevu"
            count={todaySummary.appointmentsScheduled}
            color="var(--color-success)"
            icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="3" width="12" height="11" rx="2" stroke="currentColor" strokeWidth="1.5"/><path d="M2 7h12M6 1v3M10 1v3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/></svg>}
          />
        </div>
      </Panel>

      {/* Is durum + onboarding funnel */}
      <div className="grid gap-4 xl:grid-cols-2">
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Is Durum Dagilimi</h3>
          <div className="mt-5 space-y-3">
            <BarRow label="Beklemede" count={jobBreakdown.pending} total={jobTotal} color="var(--color-warning)" />
            <BarRow label="Devam Ediyor" count={jobBreakdown.inProgress} total={jobTotal} color="var(--color-brand)" />
            <BarRow label="Tamamlandi" count={jobBreakdown.completed} total={jobTotal} color="var(--color-success)" />
            <BarRow label="Iptal" count={jobBreakdown.cancelled} total={jobTotal} color="var(--color-danger)" />
          </div>
          <div className="mt-4 text-xs text-[var(--color-copy)]">Toplam: {jobTotal} is</div>
        </Panel>

        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Provider Onboarding</h3>
          <p className="mt-1 text-sm text-[var(--color-copy)]">Basvuru asamasina gore dagilim</p>
          <div className="mt-5 space-y-3">
            <BarRow label="Incelemede" count={onboardingFunnel.pending} total={funnelMax} color="var(--color-warning)" />
            <BarRow label="Revizyon" count={onboardingFunnel.needsRevision} total={funnelMax} color="var(--color-brand)" />
            <BarRow label="Onaylanan" count={onboardingFunnel.approved} total={funnelMax} color="var(--color-success)" />
            <BarRow label="Reddedilen" count={onboardingFunnel.rejected} total={funnelMax} color="var(--color-danger)" />
          </div>
          <div className="mt-4 text-xs text-[var(--color-copy)]">Toplam: {onboardingFunnel.total} basvuru</div>
        </Panel>
      </div>

      {/* Kategori + son aktivite */}
      <div className="grid gap-4 xl:grid-cols-2">
        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Kategori Bazli Isler</h3>
          {categoryDistribution.length > 0 ? (
            <div className="mt-5 space-y-3">
              {categoryDistribution.map((cat) => (
                <div key={cat.name} className="flex items-center gap-3">
                  <span className="w-28 flex-shrink-0 truncate text-sm text-[var(--color-copy)]">{cat.name}</span>
                  <div className="h-2 flex-1 overflow-hidden rounded-full bg-[var(--color-line)]">
                    <div className="h-full rounded-full bg-[var(--color-brand)]" style={{ width: `${(cat.count / maxCat) * 100}%` }} />
                  </div>
                  <span className="w-8 flex-shrink-0 text-right text-xs font-medium text-[var(--color-ink)]">{cat.count}</span>
                </div>
              ))}
            </div>
          ) : (
            <p className="mt-5 text-sm text-[var(--color-copy)]">Henuz veri yok.</p>
          )}
        </Panel>

        <Panel className="p-6">
          <h3 className="text-xl font-semibold tracking-tight">Son Aktivite</h3>
          {recentActivity.length > 0 ? (
            <div className="mt-5 space-y-3">
              {recentActivity.map((item) => (
                <ActivityRow key={item.id} item={item} />
              ))}
            </div>
          ) : (
            <p className="mt-5 text-sm text-[var(--color-copy)]">Henuz aktivite yok.</p>
          )}
        </Panel>
      </div>

      {/* Onay bekleyen provider tablosu */}
      <Panel className="p-4 md:p-5">
        <div className="mb-4">
          <h3 className="text-xl font-semibold tracking-tight">Onay Bekleyen Provider</h3>
          <p className="mt-1 text-sm text-[var(--color-copy)]">Inceleme ve karar bekleyen hizmet veren basvurulari.</p>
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
        <div className="h-full rounded-full transition-all" style={{ width: `${pct}%`, backgroundColor: color }} />
      </div>
      <span className="w-8 flex-shrink-0 text-right text-xs font-medium text-[var(--color-ink)]">{count}</span>
      <span className="w-10 flex-shrink-0 text-right text-xs text-[var(--color-copy)]">%{Math.round(pct)}</span>
    </div>
  );
}

function TodayCard({ label, count, color, icon }: { label: string; count: number; color: string; icon: React.ReactNode }) {
  return (
    <div className="flex items-center gap-4 rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
      <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full" style={{ backgroundColor: `color-mix(in srgb, ${color} 12%, transparent)` }}>
        <span style={{ color }}>{icon}</span>
      </div>
      <div>
        <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">{label}</div>
        <div className="mt-0.5 text-xl font-bold" style={{ color }}>{count}</div>
      </div>
    </div>
  );
}

function ActivityRow({ item }: { item: ActivityItem }) {
  const icon = (() => {
    switch (item.type) {
      case "job_created": return <circle cx="8" cy="8" r="3" fill="var(--color-brand)" />;
      case "offer_created": return <circle cx="8" cy="8" r="3" fill="var(--color-warning)" />;
      case "offer_accepted": return <circle cx="8" cy="8" r="3" fill="var(--color-success)" />;
      case "job_completed": return <circle cx="8" cy="8" r="3" fill="var(--color-success)" />;
      case "appointment_scheduled": return <circle cx="8" cy="8" r="3" fill="var(--color-brand)" />;
      case "provider_applied": return <circle cx="8" cy="8" r="3" fill="var(--color-warning)" />;
    }
  })();

  const timeAgo = getTimeAgo(new Date(item.time));

  return (
    <div className="flex gap-3">
      <div className="mt-1.5 flex-shrink-0">
        <svg width="16" height="16" viewBox="0 0 16 16" fill="none">
          {icon}
        </svg>
      </div>
      <div className="min-w-0 flex-1">
        <p className="text-sm font-medium">{item.title}</p>
        <p className="mt-0.5 truncate text-xs text-[var(--color-copy)]">{item.detail}</p>
      </div>
      <span className="flex-shrink-0 text-xs text-[var(--color-copy)]">{timeAgo}</span>
    </div>
  );
}

function getTimeAgo(date: Date): string {
  const diff = Date.now() - date.getTime();
  const mins = Math.floor(diff / 60000);
  if (mins < 1) return "simdi";
  if (mins < 60) return `${mins} dk`;
  const hours = Math.floor(mins / 60);
  if (hours < 24) return `${hours} sa`;
  const days = Math.floor(hours / 24);
  return `${days} gun`;
}
