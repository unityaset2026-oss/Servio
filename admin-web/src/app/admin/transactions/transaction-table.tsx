"use client";

import { useState, useMemo } from "react";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { DetailDrawer } from "@/components/ui/detail-drawer";
import { SearchInput } from "@/components/ui/search-input";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { type TransactionItem, type TransactionStatus } from "@/features/transactions/mock-data";

function statusTone(status: TransactionStatus): "approved" | "pending" | "danger" | "revision" {
  switch (status) {
    case "successful": return "approved";
    case "pending": return "pending";
    case "failed": return "danger";
    case "refunded": return "revision";
  }
}

function statusLabel(status: TransactionStatus): string {
  switch (status) {
    case "successful": return "Basarili";
    case "pending": return "Beklemede";
    case "failed": return "Basarisiz";
    case "refunded": return "Iade Edildi";
  }
}

function formatCurrency(amount: number): string {
  return new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(amount);
}

const columns: Column<TransactionItem>[] = [
  { key: "id", header: "Islem ID", render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.id}</span> },
  { key: "userName", header: "Kullanici", render: (row) => <span className="font-medium">{row.userName}</span> },
  { key: "amount", header: "Tutar", render: (row) => <span className="font-mono">{formatCurrency(row.amount)}</span> },
  { key: "commission", header: "Komisyon", render: (row) => <span className="font-mono text-[var(--color-copy)]">{formatCurrency(row.commission)}</span> },
  { key: "status", header: "Durum", render: (row) => <StatusBadge tone={statusTone(row.status)}>{statusLabel(row.status)}</StatusBadge> },
  { key: "date", header: "Tarih", render: (row) => <span className="text-[var(--color-copy)]">{row.date}</span> },
];

type TransactionTableProps = {
  transactions: TransactionItem[];
};

export function TransactionTable({ transactions }: TransactionTableProps) {
  const [selected, setSelected] = useState<TransactionItem | null>(null);
  const [search, setSearch] = useState("");

  const filtered = useMemo(() => {
    if (!search.trim()) return transactions;
    const q = search.toLowerCase();
    return transactions.filter(
      (t) =>
        t.id.toLowerCase().includes(q) ||
        t.userName.toLowerCase().includes(q) ||
        t.userId.toLowerCase().includes(q) ||
        t.jobId.toLowerCase().includes(q),
    );
  }, [transactions, search]);

  const stats = useMemo(() => {
    const total = transactions.reduce((sum, t) => sum + t.amount, 0);
    const totalCommission = transactions.reduce((sum, t) => sum + t.commission, 0);
    const pending = transactions.filter((t) => t.status === "pending").length;
    const successful = transactions.filter((t) => t.status === "successful").length;
    return { total, totalCommission, pending, successful };
  }, [transactions]);

  return (
    <ErrorBoundary>
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader title="Finansal Islemler" description="Tum islem gecmisi, komisyonlar ve odeme detaylari." updatedAt="Bugun 11:45" />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Toplam Ciro" value={formatCurrency(stats.total)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} trend={{ value: "+12.5% bu ay", direction: "up" }} />
        <StatCard label="Toplam Komisyon" value={formatCurrency(stats.totalCommission)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M8 5v6M5.5 8h5" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} trend={{ value: "+8.3% bu ay", direction: "up" }} />
        <StatCard label="Bekleyen Islem" value={String(stats.pending)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Basarili Islem" value={String(stats.successful)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} trend={{ value: "%92 basari", direction: "up" }} />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Islem Gecmisi</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Tum finansal islemlerin detayli listesi.</p>
          </div>
          <div className="w-full sm:w-64">
            <SearchInput
              value={search}
              onChange={setSearch}
              placeholder="ID, isim ara..."
            />
          </div>
        </div>
        <DataTable columns={columns} rows={filtered} getRowKey={(row) => row.id} onRowClick={(row) => setSelected(row)} emptyMessage="Aramanizla eslesen islem bulunamadi." />
      </Panel>

      <DetailDrawer open={!!selected} onClose={() => setSelected(null)} title="Islem Detayi" footer={<button onClick={() => setSelected(null)} className="w-full rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]">Kapat</button>}>
        {selected && (
          <div className="space-y-5">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Islem Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Islem ID</span><span className="font-mono font-medium">{selected.id}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is ID</span><span className="font-mono">{selected.jobId}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tutar</span><span className="font-mono font-medium">{formatCurrency(selected.amount)}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Komisyon</span><span className="font-mono">{formatCurrency(selected.commission)}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Odeme Yontemi</span><span>{selected.paymentMethod}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tarih</span><span>{selected.date}</span></div>
              </div>
            </div>
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Kullanici Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Ad Soyad</span><span className="font-medium">{selected.userName}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Kullanici ID</span><span className="font-mono text-xs">{selected.userId}</span></div>
              </div>
            </div>
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Durum</div>
              <div className="mt-3"><StatusBadge tone={statusTone(selected.status)}>{statusLabel(selected.status)}</StatusBadge></div>
            </div>
          </div>
        )}
      </DetailDrawer>
    </div>
    </ErrorBoundary>
  );
}
