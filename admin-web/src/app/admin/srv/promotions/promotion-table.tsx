"use client";

import { useState, useMemo } from "react";
import { useRouter } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { DataTable, type Column } from "@/components/ui/data-table";
import { SearchInput } from "@/components/ui/search-input";
import { Pagination } from "@/components/ui/pagination";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { SrvStatusBadge } from "@/components/srv/srv-status-badge";
import { SrvActionModal } from "@/components/srv/srv-action-modal";
import { SrvTabs } from "@/components/srv/srv-tabs";
import type { SrvPromotionItem } from "@/lib/data/srv";

const PAGE_SIZE = 20;

const promotionTypeLabels: Record<string, string> = {
  profile_boost: "Profil One Cikarma",
  category_boost: "Kategori One Cikarma",
  campaign_boost: "Kampanya One Cikarma",
  offer_highlight: "Teklif One Cikarma",
};

const columns: Column<SrvPromotionItem>[] = [
  {
    key: "id",
    header: "ID",
    render: (row) => (
      <span className="font-mono text-xs text-[var(--color-copy)]">
        {row.id.slice(0, 8)}
      </span>
    ),
  },
  {
    key: "providerName",
    header: "Hizmet Veren",
    render: (row) => (
      <span className="font-medium">{row.providerName}</span>
    ),
  },
  {
    key: "promotionType",
    header: "Reklam Turu",
    render: (row) => (
      <span className="text-[var(--color-copy)]">
        {promotionTypeLabels[row.promotionType] || row.promotionType}
      </span>
    ),
  },
  {
    key: "pointsSpent",
    header: "Harcanan SRV",
    render: (row) => (
      <span className="font-mono font-medium">{row.pointsSpent}</span>
    ),
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <SrvStatusBadge status={row.status} />,
  },
  {
    key: "time",
    header: "Sure",
    render: (row) => (
      <span className="text-xs text-[var(--color-copy)]">
        {row.startTime} - {row.endTime}
      </span>
    ),
  },
];

type PromotionTableProps = {
  promotions: SrvPromotionItem[];
  total: number;
  page: number;
};

export function PromotionTable({
  promotions,
  total,
  page,
}: PromotionTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [modalTarget, setModalTarget] = useState<{
    id: string;
    label: string;
    type: "cancel_promotion";
  } | null>(null);

  const filtered = useMemo(() => {
    if (!search.trim()) return promotions;
    const q = search.toLowerCase();
    return promotions.filter(
      (p) =>
        p.id.toLowerCase().includes(q) ||
        p.providerName.toLowerCase().includes(q) ||
        p.promotionType.toLowerCase().includes(q),
    );
  }, [promotions, search]);

  const activeCount = promotions.filter((p) => p.status === "active").length;

  const allColumns: Column<SrvPromotionItem>[] = [
    ...columns,
    {
      key: "actions",
      header: "Islem",
      render: (row) =>
        row.status === "active" ? (
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: promotionTypeLabels[row.promotionType] || row.promotionType,
                type: "cancel_promotion",
              });
            }}
            className="rounded-full bg-[rgba(143,45,36,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-danger)] transition hover:bg-[rgba(143,45,36,0.2)]"
          >
            Iptal Et
          </button>
        ) : (
          <span className="text-xs text-[var(--color-copy)]">-</span>
        ),
    },
  ];

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <SrvTabs />

        <div className="grid gap-4 sm:grid-cols-3">
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Toplam Reklam
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
              {total}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Aktif
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-success)]">
              {activeCount}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Toplam Harcanan SRV
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-brand)]">
              {promotions.reduce((sum, p) => sum + p.pointsSpent, 0)}
            </div>
          </Panel>
        </div>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Reklam Gecmisi
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Provider one cikarma ve reklam harcamalari.
              </p>
            </div>
            <div className="w-full sm:w-64">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="Reklam ara..."
              />
            </div>
          </div>
          <DataTable
            columns={allColumns}
            rows={filtered}
            getRowKey={(row) => row.id}
            emptyMessage="Reklam bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) =>
              router.push(`/admin/srv/promotions?page=${p}`)
            }
          />
        </Panel>

        <SrvActionModal
          open={modalTarget !== null}
          onClose={() => setModalTarget(null)}
          actionType={modalTarget?.type ?? "cancel_promotion"}
          itemId={modalTarget?.id ?? ""}
          itemLabel={modalTarget?.label ?? ""}
        />
      </div>
    </ErrorBoundary>
  );
}
