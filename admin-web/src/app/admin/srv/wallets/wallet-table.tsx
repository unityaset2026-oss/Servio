"use client";

import { useState, useMemo } from "react";
import { useRouter } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { DataTable, type Column } from "@/components/ui/data-table";
import { SearchInput } from "@/components/ui/search-input";
import { Pagination } from "@/components/ui/pagination";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { SrvActionModal } from "@/components/srv/srv-action-modal";
import { SrvTabs } from "@/components/srv/srv-tabs";
import type { SrvWalletItem } from "@/lib/data/srv";

const PAGE_SIZE = 20;

const roleLabels: Record<string, string> = {
  customer: "Musteri",
  provider: "Hizmet Veren",
};

function frozenStyle(frozen: number): string {
  if (frozen > 0) return "text-[var(--color-danger)]";
  return "text-[var(--color-copy)]";
}

type WalletTableProps = {
  wallets: SrvWalletItem[];
  total: number;
  page: number;
};

export function WalletTable({ wallets, total, page }: WalletTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [modalTarget, setModalTarget] = useState<{
    id: string;
    label: string;
    type: "freeze" | "unfreeze";
  } | null>(null);

  const filtered = useMemo(() => {
    if (!search.trim()) return wallets;
    const q = search.toLowerCase();
    return wallets.filter(
      (w) =>
        w.id.toLowerCase().includes(q) ||
        w.profileName.toLowerCase().includes(q),
    );
  }, [wallets, search]);

  const columns: Column<SrvWalletItem>[] = [
    {
      key: "id",
      header: "Cuzdan ID",
      render: (row) => (
        <span className="font-mono text-xs text-[var(--color-copy)]">
          {row.id.slice(0, 8)}
        </span>
      ),
    },
    {
      key: "profileName",
      header: "Kullanici",
      render: (row) => (
        <span className="font-medium">{row.profileName}</span>
      ),
    },
    {
      key: "role",
      header: "Rol",
      render: (row) => (
        <span className="text-xs text-[var(--color-copy)]">
          {roleLabels[row.role] || row.role}
        </span>
      ),
    },
    {
      key: "totalPoints",
      header: "Toplam",
      render: (row) => (
        <span className="font-mono font-medium">{row.totalPoints}</span>
      ),
    },
    {
      key: "availablePoints",
      header: "Kullanilabilir",
      render: (row) => (
        <span className="font-mono text-[var(--color-success)]">
          {row.availablePoints}
        </span>
      ),
    },
    {
      key: "pendingPoints",
      header: "Bekleyen",
      render: (row) => (
        <span className="font-mono text-[var(--color-warning)]">
          {row.pendingPoints}
        </span>
      ),
    },
    {
      key: "frozenPoints",
      header: "Dondurulan",
      render: (row) => (
        <span className={`font-mono ${frozenStyle(row.frozenPoints)}`}>
          {row.frozenPoints}
        </span>
      ),
    },
    {
      key: "updatedAt",
      header: "Guncelleme",
      render: (row) => (
        <span className="text-xs text-[var(--color-copy)]">
          {row.updatedAt}
        </span>
      ),
    },
    {
      key: "actions",
      header: "Islem",
      render: (row) =>
        row.frozenPoints > 0 ? (
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: row.profileName,
                type: "unfreeze",
              });
            }}
            className="rounded-full bg-[rgba(51,107,79,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-success)] transition hover:bg-[rgba(51,107,79,0.2)]"
          >
            Coz
          </button>
        ) : (
          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              setModalTarget({
                id: row.id,
                label: row.profileName,
                type: "freeze",
              });
            }}
            className="rounded-full bg-[rgba(138,97,22,0.12)] px-3 py-1 text-xs font-medium text-[var(--color-warning)] transition hover:bg-[rgba(138,97,22,0.2)]"
          >
            Dondur
          </button>
        ),
    },
  ];

  const totalAvailable = wallets.reduce(
    (sum, w) => sum + w.availablePoints,
    0,
  );
  const totalFrozen = wallets.reduce((sum, w) => sum + w.frozenPoints, 0);

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <SrvTabs />

        <div className="grid gap-4 sm:grid-cols-3">
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Toplam Cuzdan
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-ink)]">
              {total}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Kullanilabilir SRV
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-success)]">
              {totalAvailable}
            </div>
          </Panel>
          <Panel className="p-5">
            <div className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">
              Dondurulan SRV
            </div>
            <div className="mt-2 text-2xl font-bold tracking-[-0.48px] text-[var(--color-danger)]">
              {totalFrozen}
            </div>
          </Panel>
        </div>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Cuzdanlar
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Tum kullanici ve provider SRV cuzdanlari.
              </p>
            </div>
            <div className="w-full sm:w-64">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="Cuzdan ara..."
              />
            </div>
          </div>
          <DataTable
            columns={columns}
            rows={filtered}
            getRowKey={(row) => row.id}
            emptyMessage="Cuzdan bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) =>
              router.push(`/admin/srv/wallets?page=${p}`)
            }
          />
        </Panel>

        <SrvActionModal
          open={modalTarget !== null}
          onClose={() => setModalTarget(null)}
          actionType={modalTarget?.type ?? "freeze"}
          itemId={modalTarget?.id ?? ""}
          itemLabel={modalTarget?.label ?? ""}
        />
      </div>
    </ErrorBoundary>
  );
}
