"use client";

import { useState, useMemo } from "react";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { type JobItem, type JobStatus, jobStatusTone, jobStatusLabel } from "@/types/admin-domain";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { useRouter } from "next/navigation";
import { completeJob, cancelJob } from "@/actions/job-actions";
import { useToast } from "@/components/ui/toast";
import { Pagination } from "@/components/ui/pagination";
import { formatCurrency } from "@/lib/utils/format";

const columns: Column<JobItem>[] = [
  {
    key: "id",
    header: "Is ID",
    render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.id}</span>,
  },
  {
    key: "providerName",
    header: "Hizmet Veren",
    render: (row) => <span className="font-medium">{row.providerName}</span>,
  },
  {
    key: "customerName",
    header: "Musteri",
    render: (row) => <span>{row.customerName}</span>,
  },
  {
    key: "category",
    header: "Kategori",
    render: (row) => <span className="text-[var(--color-copy)]">{row.category}</span>,
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <StatusBadge tone={jobStatusTone(row.status)}>{jobStatusLabel(row.status)}</StatusBadge>,
  },
];

const PAGE_SIZE = 20;

type JobTableProps = {
  jobs: JobItem[];
  total: number;
  page: number;
};

export function JobTable({ jobs, total, page }: JobTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const { toast } = useToast();
  const [selected, setSelected] = useState<JobItem | null>(null);
  const [statusFilter, setStatusFilter] = useState<JobStatus | "all">("all");
  const [processing, setProcessing] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const [adminNote, setAdminNote] = useState("");

  const canComplete = selected && (selected.status === "in_progress" || selected.status === "pending");
  const canCancel = selected && (selected.status === "pending" || selected.status === "in_progress");

  async function handleComplete() {
    if (!selected) return;
    setProcessing(true);
    setActionError(null);
    const result = await completeJob(selected.id, adminNote);
    if (result.success) {
      toast("Is tamamlandi olarak isaretlendi.", "success");
      setSelected(null);
      setAdminNote("");
    } else {
      setActionError(result.error);
      toast(result.error, "error");
    }
    setProcessing(false);
  }

  async function handleCancel() {
    if (!selected) return;
    setProcessing(true);
    setActionError(null);
    const result = await cancelJob(selected.id, adminNote);
    if (result.success) {
      toast("Is iptal edildi.", "success");
      setSelected(null);
      setAdminNote("");
    } else {
      setActionError(result.error);
      toast(result.error, "error");
    }
    setProcessing(false);
  }

  const stats = useMemo(() => {
    const inProgress = jobs.filter((j) => j.status === "in_progress").length;
    const completed = jobs.filter((j) => j.status === "completed").length;
    const pending = jobs.filter((j) => j.status === "pending").length;
    return { inProgress, completed, pending };
  }, [jobs]);

  const filteredJobs = useMemo(
    () => (statusFilter === "all" ? jobs : jobs.filter((j) => j.status === statusFilter)),
    [statusFilter, jobs],
  );

  const filterTabs: { key: JobStatus | "all"; label: string }[] = [
    { key: "all", label: "Tumu" },
    { key: "pending", label: "Beklemede" },
    { key: "in_progress", label: "Devam Ediyor" },
    { key: "completed", label: "Tamamlandi" },
    { key: "cancelled", label: "Iptal" },
  ];

  return (
    <ErrorBoundary>
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Is Yonetimi"
          description="Tum isler, durumlari ve detaylari."
          updatedAt="Bugun 12:15"
          actions={
            <div className="flex gap-2">
              {filterTabs.map((tab) => (
                <button
                  key={tab.key}
                  onClick={() => setStatusFilter(tab.key)}
                  className={`rounded-full px-3 py-1.5 text-xs font-medium transition ${
                    statusFilter === tab.key
                      ? "bg-[var(--color-brand)] text-white"
                      : "bg-[var(--color-panel-strong)] text-[var(--color-copy)] hover:text-[var(--color-ink)]"
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </div>
          }
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Toplam Is" value={String(total)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Bekleyen (sayfa)" value={String(stats.pending)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Devam Eden (sayfa)" value={String(stats.inProgress)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Tamamlanan (sayfa)" value={String(stats.completed)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} />
      </div>

      <div className="grid gap-4 xl:grid-cols-[1fr_1.2fr]">
        <Panel className="p-4 md:p-5">
          <div className="mb-4">
            <h3 className="text-xl font-semibold tracking-tight">Is Listesi</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Secim yapmak icin satira tiklayin.</p>
          </div>
          <DataTable
            columns={columns}
            rows={filteredJobs}
            getRowKey={(row) => row.id}
            onRowClick={(row) => {
              setSelected(row);
              setActionError(null);
              setAdminNote("");
            }}
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) => router.push(`/admin/jobs?page=${p}`)}
          />
        </Panel>

        <Panel className="p-6">
          {selected ? (
            <div className="space-y-5">
              <div className="flex items-center justify-between">
                <h3 className="text-xl font-semibold tracking-tight">Is Detayi</h3>
                <StatusBadge tone={jobStatusTone(selected.status)}>{jobStatusLabel(selected.status)}</StatusBadge>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Genel Bilgi</div>
                <div className="mt-3 space-y-2 text-sm">
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Is ID</span><span className="font-mono text-xs">{selected.id}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Kategori</span><span>{selected.category}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tutar</span><span className="font-mono font-medium">{formatCurrency(selected.amount)}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Tarih</span><span>{selected.date}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Sehir</span><span>{selected.city}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Adres</span><span>{selected.address}</span></div>
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Kisiler</div>
                <div className="mt-3 space-y-2 text-sm">
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Hizmet Veren</span><span className="font-medium">{selected.providerName}</span></div>
                  <div className="flex justify-between"><span className="text-[var(--color-copy)]">Musteri</span><span>{selected.customerName}</span></div>
                </div>
              </div>
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Aciklama</div>
                <p className="mt-2 text-sm leading-5">{selected.description}</p>
              </div>
              {selected.timeline.length > 0 && (
                <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] p-4">
                  <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Surec Gecmisi</div>
                  <div className="mt-3 space-y-3">
                    {selected.timeline.map((entry, idx) => (
                      <div key={idx} className="flex gap-3">
                        <div className="mt-1.5 h-2 w-2 flex-shrink-0 rounded-full bg-[var(--color-brand)]" />
                        <div className="flex-1">
                          <div className="text-sm font-medium">{entry.note}</div>
                          <div className="text-xs text-[var(--color-copy)]">{entry.date}</div>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              )}
              {(canComplete || canCancel) && (
                <div>
                  {actionError && (
                    <div className="mb-3 rounded-xl border border-[var(--color-danger)] bg-[rgba(143,45,36,0.06)] px-3 py-2 text-xs text-[var(--color-danger)]">
                      {actionError}
                    </div>
                  )}
                  <div className="mb-3">
                    <label className="text-xs font-medium text-[var(--color-ink)]">
                      Admin Notu
                    </label>
                    <textarea
                      className="mt-2 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)]"
                      rows={3}
                      placeholder="Durum degisikligi gerekcesini yazin..."
                      value={adminNote}
                      onChange={(e) => setAdminNote(e.target.value)}
                    />
                  </div>
                  <div className="flex gap-3 pt-2">
                    {canComplete && (
                      <button
                        className="flex-1 rounded-full bg-[var(--color-success)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                        onClick={handleComplete}
                        disabled={processing}
                      >
                        {processing ? "Isleniyor..." : "Tamamlandi"}
                      </button>
                    )}
                    {canCancel && (
                      <button
                        className="flex-1 rounded-full bg-[var(--color-danger)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                        onClick={handleCancel}
                        disabled={processing}
                      >
                        {processing ? "Isleniyor..." : "Iptal Et"}
                      </button>
                    )}
                  </div>
                </div>
              )}
            </div>
          ) : (
            <div className="flex h-full min-h-[300px] items-center justify-center">
              <div className="text-center">
                <div className="text-[var(--color-copy)]">
                  <svg width="40" height="40" viewBox="0 0 24 24" fill="none" className="mx-auto mb-3 opacity-40">
                    <circle cx="11" cy="11" r="7" stroke="currentColor" strokeWidth="1.5"/><path d="M21 21l-4.3-4.3" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/>
                  </svg>
                </div>
                <p className="text-sm text-[var(--color-copy)]">Detaylari goruntulemek icin<br/>soldan bir is secin.</p>
              </div>
            </div>
          )}
        </Panel>
      </div>
    </div>
    </ErrorBoundary>
  );
}
