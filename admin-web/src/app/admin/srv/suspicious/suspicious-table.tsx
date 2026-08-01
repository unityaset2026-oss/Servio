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
import type { SrvTransactionItem } from "@/lib/data/srv";

const PAGE_SIZE = 20;

type SuspiciousTableProps = {
  transactions: SrvTransactionItem[];
  total: number;
  page: number;
};

export function SuspiciousTable({
  transactions,
  total,
  page,
}: SuspiciousTableProps) {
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
      key: "riskReason",
      header: "Risk Nedeni",
      render: (row) => (
        <span className="max-w-[200px] truncate text-xs text-[var(--color-danger)]">
          {row.riskReason || "-"}
        </span>
      ),
    },
    {
      key: "status",
      header: "Durum",
      render: (row) => <SrvStatusBadge status={row.status} />,
    },
    { key: "date", header: "Tarih", render: (row) => row.date },
    {
      key: "actions",
      header: "Islem",
      render: (row) => (
        <div className="flex gap-2">
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: `${row.type} - ${row.customerName}`,
                type: "approve",
              });
            }}
            className="rounded-full bg-[rgba(51,107,79,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-success)] transition hover:bg-[rgba(51,107,79,0.2)]"
          >
            Onayla
          </button>
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: `${row.type} - ${row.customerName}`,
                type: "cancel",
              });
            }}
            className="rounded-full bg-[rgba(143,45,36,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-danger)] transition hover:bg-[rgba(143,45,36,0.2)]"
          >
            Iptal
          </button>
        </div>
      ),
    },
  ];

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <SrvTabs />

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Supheli Islemler
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Risk bayragi isaretlenmis, inceleme bekleyen islemler.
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
            emptyMessage="Supheli islem bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) =>
              router.push(`/admin/srv/suspicious?page=${p}`)
            }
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
