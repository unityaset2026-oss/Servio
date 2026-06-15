import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";

const stats = [
  { label: "Bekleyen provider", value: "24", detail: "Son 24 saatte +6" },
  { label: "Revizyon gereken", value: "08", detail: "Belge eksiği yüksek" },
  { label: "Acil inceleme", value: "03", detail: "Riskli kayit flag'li" },
  { label: "Bugun karar", value: "17", detail: "Onay + red toplamı" },
];

export default function AdminDashboardPage() {
  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <div className="flex flex-col gap-6 md:flex-row md:items-end md:justify-between">
          <div>
            <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
              Dashboard
            </div>
            <h2 className="mt-2 text-3xl font-semibold tracking-tight">
              Operasyon özeti
            </h2>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-[var(--color-copy)]">
              Bu ilk scaffold sürümü admin login, provider review ve temel
              karar akışını oturtmak için dar kapsamda hazırlandı.
            </p>
          </div>
          <div className="rounded-full bg-[var(--color-brand-soft)] px-4 py-2 text-sm font-medium text-[var(--color-brand-strong)]">
            Faz 1: Review Queue
          </div>
        </div>
      </Panel>

      <div className="grid gap-4 xl:grid-cols-4">
        {stats.map((stat) => (
          <Panel key={stat.label} className="p-6">
            <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
              {stat.label}
            </div>
            <div className="mt-4 text-4xl font-semibold tracking-tight">
              {stat.value}
            </div>
            <div className="mt-2 text-sm text-[var(--color-copy)]">
              {stat.detail}
            </div>
          </Panel>
        ))}
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex items-center justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">
              Pending provider queue
            </h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">
              İlk sprintte en yüksek iş değeri üreten yüzey.
            </p>
          </div>
        </div>
        <ProviderReviewTable />
      </Panel>
    </div>
  );
}
