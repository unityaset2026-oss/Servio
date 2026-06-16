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
import { type AppointmentItem, appointmentStatusTone, appointmentStatusLabel } from "@/lib/data/appointments";

const columns: Column<AppointmentItem>[] = [
  { key: "id", header: "Randevu ID", render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.id}</span> },
  { key: "jobTitle", header: "Is", render: (row) => <span className="font-medium">{row.jobTitle}</span> },
  { key: "customerName", header: "Musteri", render: (row) => <span>{row.customerName}</span> },
  { key: "providerName", header: "Hizmet Veren", render: (row) => <span>{row.providerName}</span> },
  { key: "scheduledAt", header: "Randevu Tarihi", render: (row) => <span className="text-[var(--color-copy)]">{row.scheduledAt}</span> },
  { key: "status", header: "Durum", render: (row) => <StatusBadge tone={appointmentStatusTone(row.status)}>{appointmentStatusLabel(row.status)}</StatusBadge> },
];

const PAGE_SIZE = 20;

type AppointmentTableProps = {
  appointments: AppointmentItem[];
  total: number;
  page: number;
};

export function AppointmentTable({ appointments, total, page }: AppointmentTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [selected, setSelected] = useState<AppointmentItem | null>(null);
  const [search, setSearch] = useState("");

  const filtered = useMemo(() => {
    if (!search.trim()) return appointments;
    const q = search.toLowerCase();
    return appointments.filter(
      (a) =>
        a.id.toLowerCase().includes(q) ||
        a.jobTitle.toLowerCase().includes(q) ||
        a.customerName.toLowerCase().includes(q) ||
        a.providerName.toLowerCase().includes(q),
    );
  }, [appointments, search]);

  const stats = useMemo(() => {
    const scheduled = appointments.filter((a) => a.status === "scheduled").length;
    const inProgress = appointments.filter((a) => a.status === "in_progress").length;
    const completed = appointments.filter((a) => a.status === "completed").length;
    const cancelled = appointments.filter((a) => a.status === "cancelled").length;
    return { scheduled, inProgress, completed, cancelled };
  }, [appointments]);

  return (
    <ErrorBoundary>
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader title="Randevular" description="Tum randevular, durumlari ve detaylari." updatedAt="Bugun 12:00" />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Toplam Randevu" value={String(total)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="3" width="12" height="11" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M2 7h12M6 1v3M10 1v3" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Planlanan" value={String(stats.scheduled)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Devam Eden" value={String(stats.inProgress)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M8 4v4l3 2" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Tamamlanan" value={String(stats.completed)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Randevu Listesi</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Tum randevularin detayli listesi.</p>
          </div>
          <div className="w-full sm:w-64">
            <SearchInput value={search} onChange={setSearch} placeholder="ID, is, kisi ara..." />
          </div>
        </div>
        <DataTable columns={columns} rows={filtered} getRowKey={(row) => row.id} onRowClick={(row) => setSelected(row)} emptyMessage="Aramanizla eslesen randevu bulunamadi." />
        <Pagination currentPage={page} totalPages={totalPages} onPageChange={(p) => router.push(`/admin/appointments?page=${p}`)} />
      </Panel>

      <Modal open={!!selected} onClose={() => setSelected(null)} title="Randevu Detayi" footer={<button onClick={() => setSelected(null)} className="w-full rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]">Kapat</button>}>
        {selected && (
          <div className="space-y-5">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Randevu Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Randevu ID</span><span className="font-mono text-xs">{selected.id}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is ID</span><span className="font-mono text-xs">{selected.jobId}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Randevu Tarihi</span><span className="font-medium">{selected.scheduledAt}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Olusturma</span><span>{selected.createdAt}</span></div>
              </div>
            </div>
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Kisiler</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is</span><span>{selected.jobTitle}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Musteri</span><span>{selected.customerName}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Hizmet Veren</span><span className="font-medium">{selected.providerName}</span></div>
              </div>
            </div>
            {selected.address && (
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Adres</div>
                <p className="mt-2 text-sm leading-5">{selected.address}</p>
              </div>
            )}
            {selected.note && (
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Not</div>
                <p className="mt-2 text-sm leading-5">{selected.note}</p>
              </div>
            )}
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Durum</div>
              <div className="mt-3"><StatusBadge tone={appointmentStatusTone(selected.status)}>{appointmentStatusLabel(selected.status)}</StatusBadge></div>
            </div>
          </div>
        )}
      </Modal>
    </div>
    </ErrorBoundary>
  );
}
