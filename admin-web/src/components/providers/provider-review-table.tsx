"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import { type ProviderReviewItem } from "@/features/provider-review/mock-data";
import { fetchProviderReviewQueue } from "@/features/provider-review/queries";
import { StatusBadge } from "@/components/ui/status-badge";

function statusLabel(status: ProviderReviewItem["verificationStatus"]) {
  switch (status) {
    case "approved":
      return { tone: "approved" as const, label: "Onaylandi" };
    case "needs_revision":
      return { tone: "revision" as const, label: "Revizyon" };
    default:
      return { tone: "pending" as const, label: "Beklemede" };
  }
}

export function ProviderReviewTable() {
  const [queue, setQueue] = useState<ProviderReviewItem[]>([]);

  useEffect(() => {
    async function load() {
      const data = await fetchProviderReviewQueue();
      setQueue(data);
    }
    load();
  }, []);

  if (queue.length === 0) {
    return (
      <div className="px-4 py-12 text-center text-sm text-[var(--color-copy)]">
        Goruntulenecek basvuru yok.
      </div>
    );
  }

  return (
    <div className="overflow-hidden rounded-[28px] border border-[var(--color-line)] bg-[var(--color-panel-strong)]">
      <table className="min-w-full border-collapse">
        <thead>
          <tr className="border-b border-[var(--color-line)] text-left text-xs tracking-[0.18em] uppercase text-[var(--color-copy)]">
            <th className="px-5 py-4 font-medium">Hizmet Veren</th>
            <th className="px-5 py-4 font-medium">Kategori</th>
            <th className="px-5 py-4 font-medium">Durum</th>
            <th className="px-5 py-4 font-medium">Tamamlama</th>
            <th className="px-5 py-4 font-medium">Aksiyon</th>
          </tr>
        </thead>
        <tbody>
          {queue.map((provider) => {
            const status = statusLabel(provider.verificationStatus);

            return (
              <tr
                key={provider.id}
                className="border-b border-[var(--color-line)] last:border-b-0"
              >
                <td className="px-5 py-4">
                  <div className="font-medium">{provider.fullName}</div>
                  <div className="mt-1 text-sm text-[var(--color-copy)]">
                    {provider.city} • {provider.submittedAt}
                  </div>
                </td>
                <td className="px-5 py-4 text-sm text-[var(--color-copy)]">
                  {provider.category}
                </td>
                <td className="px-5 py-4">
                  <StatusBadge tone={status.tone}>{status.label}</StatusBadge>
                </td>
                <td className="px-5 py-4 text-sm text-[var(--color-copy)]">
                  %{provider.completionRate} • Eksik belge:{" "}
                  {provider.missingDocuments}
                </td>
                <td className="px-5 py-4">
                  <Link
                    href={`/admin/providers/${provider.id}`}
                    className="inline-flex rounded-full border border-[var(--color-line)] px-4 py-2 text-sm font-medium transition hover:border-[var(--color-brand)] hover:text-[var(--color-brand)]"
                  >
                    Incele
                  </Link>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
