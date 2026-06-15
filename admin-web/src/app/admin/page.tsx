import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";

export default function AdminDashboardPage() {
  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Panele Hos Geldiniz"
          description="Operasyon, onay ve kalite kararlari icin hizli panel. Tum metrikler ve bekleyen isler burada."
          updatedAt="Bugun 14:30"
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Toplam Kullanici"
          value="1,284"
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="6" cy="5" r="3" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M1 14c0-2.8 2.2-5 5-5 2.8 0 5 2.2 5 5" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
          trend={{ value: "+124 bu ay", direction: "up" }}
        />
        <StatCard
          label="Bekleyen Provider"
          value="24"
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
          trend={{ value: "+6 son 24 saat", direction: "up" }}
        />
        <StatCard
          label="Aktif Isler"
          value="56"
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
          trend={{ value: "%92 tamamlanma", direction: "up" }}
        />
        <StatCard
          label="Aylik Ciro"
          value="₺142,500"
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
          trend={{ value: "+18.5% gecen ay", direction: "up" }}
        />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex items-center justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Onay Bekleyen Provider</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Inceleme ve karar bekleyen hizmet veren basvurulari.</p>
          </div>
        </div>
        <ProviderReviewTable />
      </Panel>
    </div>
  );
}
