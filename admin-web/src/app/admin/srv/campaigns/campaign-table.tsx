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
import type { SrvCampaignItem } from "@/lib/data/srv";

const PAGE_SIZE = 20;

const columns: Column<SrvCampaignItem>[] = [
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
  { key: "title", header: "Kampanya", render: (row) => row.title },
  {
    key: "discountRate",
    header: "Indirim",
    render: (row) => (
      <span className="font-mono font-medium text-[var(--color-success)]">
        %{row.discountRate}
      </span>
    ),
  },
  {
    key: "isBoosted",
    header: "One Cikarildi",
    render: (row) =>
      row.isBoosted ? (
        <span className="text-xs font-medium text-[var(--color-brand)]">
          Evet
        </span>
      ) : (
        <span className="text-xs text-[var(--color-copy)]">Hayir</span>
      ),
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <SrvStatusBadge status={row.status} />,
  },
  {
    key: "dates",
    header: "Tarih",
    render: (row) => (
      <span className="text-xs text-[var(--color-copy)]">
        {row.startDate} - {row.endDate}
      </span>
    ),
  },
];

type CampaignTableProps = {
  campaigns: SrvCampaignItem[];
  total: number;
  page: number;
};

export function CampaignTable({
  campaigns,
  total,
  page,
}: CampaignTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [modalTarget, setModalTarget] = useState<{
    id: string;
    label: string;
    type: "remove_campaign";
  } | null>(null);

  const filtered = useMemo(() => {
    if (!search.trim()) return campaigns;
    const q = search.toLowerCase();
    return campaigns.filter(
      (c) =>
        c.id.toLowerCase().includes(q) ||
        c.providerName.toLowerCase().includes(q) ||
        c.title.toLowerCase().includes(q),
    );
  }, [campaigns, search]);

  const activeCount = campaigns.filter((c) => c.status === "active").length;

  const allColumns: Column<SrvCampaignItem>[] = [
    ...columns,
    {
      key: "actions",
      header: "Islem",
      render: (row) =>
        row.status !== "removed" ? (
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: row.title,
                type: "remove_campaign",
              });
            }}
            className="rounded-full bg-[rgba(143,45,36,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-danger)] transition hover:bg-[rgba(143,45,36,0.2)]"
          >
            Kaldir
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
              Toplam Kampanya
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
              One Cikarilan
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-brand)]">
              {campaigns.filter((c) => c.isBoosted).length}
            </div>
          </Panel>
        </div>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Kampanyalar
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Provider kampanyalarinin yonetimi.
              </p>
            </div>
            <div className="w-full sm:w-64">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="Kampanya ara..."
              />
            </div>
          </div>
          <DataTable
            columns={allColumns}
            rows={filtered}
            getRowKey={(row) => row.id}
            emptyMessage="Kampanya bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) =>
              router.push(`/admin/srv/campaigns?page=${p}`)
            }
          />
        </Panel>

        <SrvActionModal
          open={modalTarget !== null}
          onClose={() => setModalTarget(null)}
          actionType="remove_campaign"
          itemId={modalTarget?.id ?? ""}
          itemLabel={modalTarget?.label ?? ""}
        />
      </div>
    </ErrorBoundary>
  );
}
