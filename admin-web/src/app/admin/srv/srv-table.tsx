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
import type {
  SrvTransactionItem,
  SrvStats,
} from "@/lib/data/srv";

const PAGE_SIZE = 20;

const columns: Column<SrvTransactionItem>[] = [
  {
    key: "id",
    header: "Islem ID",
    render: (row) => (
      <span className="font-mono text-xs text-[var(--color-copy)]">
        {row.id.slice(0, 8)}
      </span>
    ),
  },
  {
    key: "customerName",
    header: "Musteri",
    render: (row) => (
      <span className="font-medium">{row.customerName}</span>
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
    key: "type",
    header: "Islem Turu",
    render: (row) => (
      <span className="text-[var(--color-copy)]">{row.type}</span>
    ),
  },
  {
    key: "points",
    header: "SRV",
    render: (row) => (
      <span className="font-mono font-medium">{row.points}</span>
    ),
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <SrvStatusBadge status={row.status} />,
  },
  { key: "date", header: "Tarih", render: (row) => row.date },
];

type SrvTableProps = {
  transactions: SrvTransactionItem[];
  total: number;
  page: number;
  stats: SrvStats;
};

export function SrvTable({ transactions, total, page, stats }: SrvTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [modalTarget, setModalTarget] = useState<{
    id: string;
    label: string;
    type: "approve" | "cancel";
  } | null>(null);

  const filtered = useMemo(() => {
    if (!search.trim()) return transactions;
    const q = search.toLowerCase();
    return transactions.filter(
      (t) =>
        t.id.toLowerCase().includes(q) ||
        t.customerName.toLowerCase().includes(q) ||
        t.providerName.toLowerCase().includes(q) ||
        t.type.toLowerCase().includes(q),
    );
  }, [transactions, search]);

  const formatNum = (n: number) =>
    new Intl.NumberFormat("tr-TR").format(n);

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <SrvTabs />

        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Toplam SRV
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
              {formatNum(stats.totalPoints)}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Toplam Islem
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
              {formatNum(stats.totalTransactions)}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Supheli Islemler
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-warning)]">
              {formatNum(stats.suspiciousCount)}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Aktif Kampanyalar
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-success)]">
              {formatNum(stats.activeCampaigns)}
            </div>
          </Panel>
        </div>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Tum Islemler
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Tum SRV puan islemlerinin detayli listesi.
              </p>
            </div>
            <div className="w-full sm:w-64">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="ID, isim ara..."
              />
            </div>
          </div>
          <DataTable
            columns={columns}
            rows={filtered}
            getRowKey={(row) => row.id}
            emptyMessage="Aramanizla eslesen islem bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) => router.push(`/admin/srv?page=${p}`)}
          />
        </Panel>

        <SrvActionModal
          open={modalTarget !== null}
          onClose={() => setModalTarget(null)}
          actionType={modalTarget?.type ?? "approve"}
          itemId={modalTarget?.id ?? ""}
          itemLabel={modalTarget?.label ?? ""}
        />
      </div>
    </ErrorBoundary>
  );
}
