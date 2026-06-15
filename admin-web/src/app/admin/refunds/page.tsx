"use client";

import { useState, useMemo, useEffect } from "react";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { DetailDrawer } from "@/components/ui/detail-drawer";
import { refundReasonLabels, type RefundItem, type RefundStatus } from "@/features/refunds/mock-data";
import { fetchRefunds } from "@/features/refunds/queries";

function statusTone(status: RefundStatus): "approved" | "pending" | "danger" | "revision" {
  switch (status) {
    case "approved": return "approved";
    case "processing": return "revision";
    case "pending": return "pending";
    case "rejected": return "danger";
  }
}

function statusLabel(status: RefundStatus): string {
  switch (status) {
    case "approved": return "Onaylandi";
    case "processing": return "Isleniyor";
    case "pending": return "Beklemede";
    case "rejected": return "Reddedildi";
  }
}

function formatCurrency(amount: number): string {
  return new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(amount);
}

const columns: Column<RefundItem>[] = [
  {
    key: "id",
    header: "Iade ID",
    render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.id}</span>,
  },
  {
    key: "jobDescription",
    header: "Is",
    render: (row) => <span className="font-medium">{row.jobDescription}</span>,
  },
  {
    key: "userName",
    header: "Kullanici",
    render: (row) => <span>{row.userName}</span>,
  },
  {
    key: "amount",
    header: "Tutar",
    render: (row) => <span className="font-mono">{formatCurrency(row.amount)}</span>,
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <StatusBadge tone={statusTone(row.status)}>{statusLabel(row.status)}</StatusBadge>,
  },
  {
    key: "date",
    header: "Tarih",
    render: (row) => <span className="text-[var(--color-copy)]">{row.date}</span>,
  },
];

export default function RefundsPage() {
  const [selected, setSelected] = useState<RefundItem | null>(null);
  const [refundList, setRefundList] = useState<RefundItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function load() {
      const data = await fetchRefunds();
      setRefundList(data);
      setIsLoading(false);
    }
    load();
  }, []);

  const stats = useMemo(() => {
    const total = refundList.length;
    const pending = refundList.filter((r) => r.status === "pending").length;
    const totalAmount = refundList.reduce((sum, r) => sum + r.amount, 0);
    const approvedAmount = refundList
      .filter((r) => r.status === "approved")
      .reduce((sum, r) => sum + r.amount, 0);
    return { total, pending, totalAmount, approvedAmount };
  }, [refundList]);

  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Iade Talepleri"
          description="Musteri iade talepleri, inceleme ve onay sureci."
          updatedAt="Bugun 12:30"
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Toplam Iade"
          value={String(stats.total)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 6l5-4 5 4M4 6v6h8V6" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
        <StatCard
          label="Bekleyen Iade"
          value={String(stats.pending)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Toplam Iade Tutari"
          value={formatCurrency(stats.totalAmount)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M8 1v14M4 5l4-4 4 4M3 11h10v2H3z" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
        <StatCard
          label="Onaylanan Tutar"
          value={formatCurrency(stats.approvedAmount)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4">
          <h3 className="text-xl font-semibold tracking-tight">Iade Talepleri</h3>
          <p className="mt-1 text-sm text-[var(--color-copy)]">Tum iade taleplerinin listesi. Detay icin satira tiklayin.</p>
        </div>
        <DataTable
          columns={columns}
          rows={refundList}
          getRowKey={(row) => row.id}
          onRowClick={setSelected}
        />
      </Panel>

      <DetailDrawer
        open={!!selected}
        onClose={() => setSelected(null)}
        title="Iade Detayi"
        footer={
          <div className="flex gap-3">
            <button className="flex-1 rounded-full bg-[var(--color-success)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90">
              Onayla
            </button>
            <button className="flex-1 rounded-full bg-[var(--color-danger)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90">
              Reddet
            </button>
          </div>
        }
      >
        {selected && (
          <div className="space-y-5">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Iade Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Iade ID</span><span className="font-mono text-xs">{selected.id}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is ID</span><span className="font-mono text-xs">{selected.jobId}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tutar</span><span className="font-mono font-medium">{formatCurrency(selected.amount)}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tarih</span><span>{selected.date}</span></div>
              </div>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Is Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is Aciklamasi</span><span>{selected.jobDescription}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Hizmet Veren</span><span>{selected.providerName}</span></div>
              </div>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Kullanici</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Ad Soyad</span><span className="font-medium">{selected.userName}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Kullanici ID</span><span className="font-mono text-xs">{selected.userId}</span></div>
              </div>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Iade Sebebi</div>
              <div className="mt-2">
                <span className="inline-flex rounded-full bg-[rgba(162,76,44,0.08)] px-2.5 py-0.5 text-xs font-medium text-[var(--color-brand)]">
                  {refundReasonLabels[selected.reason]}
                </span>
              </div>
              <p className="mt-2 text-sm leading-5 text-[var(--color-copy)]">{selected.reasonDetail}</p>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Durum</div>
              <div className="mt-3">
                <StatusBadge tone={statusTone(selected.status)}>{statusLabel(selected.status)}</StatusBadge>
              </div>
            </div>
          </div>
        )}
      </DetailDrawer>
    </div>
  );
}
