import { ProviderReviewTable } from "@/components/providers/provider-review-table";
import { Panel } from "@/components/ui/panel";

export default function ProvidersPage() {
  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <div className="text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
          Provider Review
        </div>
        <h2 className="mt-2 text-3xl font-semibold tracking-tight">
          Onay bekleyen hizmet verenler
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-[var(--color-copy)]">
          Gerçek veri bağlandığında bu yüzey `provider_profiles`,
          `provider_documents` ve profil tamamlama sinyallerini aynı karar
          akışında toplar.
        </p>
      </Panel>

      <Panel className="p-4 md:p-5">
        <ProviderReviewTable />
      </Panel>
    </div>
  );
}
