"use client";

import { useState, useMemo } from "react";
import { useRouter } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { Modal } from "@/components/ui/modal";
import { SearchInput } from "@/components/ui/search-input";
import { Pagination } from "@/components/ui/pagination";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { type OfferItem, offerStatusTone, offerStatusLabel } from "@/lib/data/offers";
import { formatCurrency } from "@/lib/utils/format";

const columns: Column<OfferItem>[] = [
  { key: "id", header: "Teklif ID", render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.id}</span> },
  { key: "jobTitle", header: "Is", render: (row) => <span className="font-medium">{row.jobTitle}</span> },
  { key: "providerName", header: "Hizmet Veren", render: (row) => <span>{row.providerName}</span> },
  { key: "price", header: "Fiyat", render: (row) => <span className="font-mono">{formatCurrency(row.price)}</span> },
  { key: "status", header: "Durum", render: (row) => <StatusBadge tone={offerStatusTone(row.status)}>{offerStatusLabel(row.status)}</StatusBadge> },
  { key: "date", header: "Tarih", render: (row) => <span className="text-[var(--color-copy)]">{row.date}</span> },
];

const PAGE_SIZE = 20;

type OfferTableProps = {
  offers: OfferItem[];
  total: number;
  page: number;
};

export function OfferTable({ offers, total, page }: OfferTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [selected, setSelected] = useState<OfferItem | null>(null);
  const [search, setSearch] = useState("");

  const filtered = useMemo(() => {
    if (!search.trim()) return offers;
    const q = search.toLowerCase();
    return offers.filter(
      (o) =>
        o.id.toLowerCase().includes(q) ||
        o.jobTitle.toLowerCase().includes(q) ||
        o.providerName.toLowerCase().includes(q) ||
        o.jobId.toLowerCase().includes(q),
    );
  }, [offers, search]);

  const stats = useMemo(() => {
    const accepted = offers.filter((o) => o.status === "accepted").length;
    const pending = offers.filter((o) => o.status === "pending").length;
    const rejected = offers.filter((o) => o.status === "rejected" || o.status === "cancelled").length;
    const totalAmount = offers.reduce((sum, o) => sum + o.price, 0);
    return { accepted, pending, rejected, totalAmount };
  }, [offers]);

  return (
    <ErrorBoundary>
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader title="Teklifler" description="Tum is teklifleri, fiyatlar ve durumlari." updatedAt="Bugun 12:00" />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Toplam Teklif" value={String(total)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Kabul Edilen" value={String(stats.accepted)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} />
        <StatCard label="Bekleyen" value={String(stats.pending)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Toplam Teklif Tutari (sayfa)" value={formatCurrency(stats.totalAmount)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Teklif Listesi</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Tum is tekliflerinin detayli listesi.</p>
          </div>
          <div className="w-full sm:w-64">
            <SearchInput value={search} onChange={setSearch} placeholder="ID, is, hizmet veren ara..." />
          </div>
        </div>
        <DataTable columns={columns} rows={filtered} getRowKey={(row) => row.id} onRowClick={(row) => setSelected(row)} emptyMessage="Aramanizla eslesen teklif bulunamadi." />
        <Pagination currentPage={page} totalPages={totalPages} onPageChange={(p) => router.push(`/admin/offers?page=${p}`)} />
      </Panel>

      <Modal open={!!selected} onClose={() => setSelected(null)} title="Teklif Detayi" footer={<button onClick={() => setSelected(null)} className="w-full rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]">Kapat</button>}>
        {selected && (
          <div className="space-y-5">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Teklif Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Teklif ID</span><span className="font-mono text-xs">{selected.id}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is ID</span><span className="font-mono text-xs">{selected.jobId}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Fiyat</span><span className="font-mono font-medium">{formatCurrency(selected.price)}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Sure</span><span>{selected.estimatedDuration || "Belirtilmemis"}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tarih</span><span>{selected.date}</span></div>
              </div>
            </div>
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Is ve Hizmet Veren</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is</span><span>{selected.jobTitle}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Hizmet Veren</span><span className="font-medium">{selected.providerName}</span></div>
              </div>
            </div>
            {selected.description && (
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Aciklama</div>
                <p className="mt-2 text-sm leading-5">{selected.description}</p>
              </div>
            )}
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Durum</div>
              <div className="mt-3"><StatusBadge tone={offerStatusTone(selected.status)}>{offerStatusLabel(selected.status)}</StatusBadge></div>
            </div>
          </div>
        )}
      </Modal>
    </div>
    </ErrorBoundary>
  );
}
