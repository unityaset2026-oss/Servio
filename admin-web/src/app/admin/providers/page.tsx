"use client";

import { useState, useMemo, useEffect } from "react";
import { useRouter } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { type ProviderReviewItem, type ProviderReviewItem as ProviderReviewType } from "@/features/provider-review/mock-data";
import { fetchProviderReviewQueue } from "@/features/provider-review/queries";

function statusTone(status: ProviderReviewType["verificationStatus"]): "approved" | "pending" | "revision" {
  switch (status) {
    case "approved": return "approved";
    case "needs_revision": return "revision";
    default: return "pending";
  }
}

function statusLabel(status: ProviderReviewType["verificationStatus"]): string {
  switch (status) {
    case "approved": return "Onaylandi";
    case "needs_revision": return "Revizyon";
    default: return "Beklemede";
  }
}

const columns: Column<ProviderReviewItem>[] = [
  {
    key: "fullName",
    header: "Hizmet Veren",
    render: (row) => (
      <div>
        <div className="font-medium">{row.fullName}</div>
        <div className="mt-0.5 text-xs text-[var(--color-copy)]">{row.city}</div>
      </div>
    ),
  },
  {
    key: "category",
    header: "Kategori",
    render: (row) => <span>{row.category}</span>,
  },
  {
    key: "verificationStatus",
    header: "Durum",
    render: (row) => <StatusBadge tone={statusTone(row.verificationStatus)}>{statusLabel(row.verificationStatus)}</StatusBadge>,
  },
  {
    key: "completionRate",
    header: "Tamamlama",
    render: (row) => (
      <div className="flex items-center gap-2">
        <div className="h-1.5 w-16 overflow-hidden rounded-full bg-[var(--color-line)]">
          <div
            className="h-full rounded-full bg-[var(--color-brand)] transition-all"
            style={{ width: `${row.completionRate}%` }}
          />
        </div>
        <span className="text-xs text-[var(--color-copy)]">%{row.completionRate}</span>
      </div>
    ),
  },
  {
    key: "submittedAt",
    header: "Basvuru Tarihi",
    render: (row) => <span className="text-[var(--color-copy)]">{row.submittedAt}</span>,
  },
];

export default function ProvidersPage() {
  const router = useRouter();
  const [statusFilter, setStatusFilter] = useState<ProviderReviewType["verificationStatus"] | "all">("all");
  const [providerList, setProviderList] = useState<ProviderReviewItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    async function load() {
      const data = await fetchProviderReviewQueue();
      setProviderList(data);
      setIsLoading(false);
    }
    load();
  }, []);

  const filtered = useMemo(
    () => (statusFilter === "all" ? providerList : providerList.filter((p) => p.verificationStatus === statusFilter)),
    [statusFilter, providerList],
  );

  const pending = providerList.filter((p) => p.verificationStatus === "pending").length;
  const revision = providerList.filter((p) => p.verificationStatus === "needs_revision").length;
  const approved = providerList.filter((p) => p.verificationStatus === "approved").length;

  const filterTabs: { key: ProviderReviewType["verificationStatus"] | "all"; label: string; count: number }[] = [
    { key: "all", label: "Tumu", count: providerList.length },
    { key: "pending", label: "Beklemede", count: pending },
    { key: "needs_revision", label: "Revizyon", count: revision },
    { key: "approved", label: "Onaylandi", count: approved },
  ];

  return (
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Saglayici Basvurulari"
          description="Onay bekleyen hizmet veren basvurulari, profil tamamlama ve belge kontrolu."
          updatedAt="Bugun 12:00"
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
                  {tab.label} ({tab.count})
                </button>
              ))}
            </div>
          }
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-3">
        <StatCard
          label="Bekleyen"
          value={String(pending)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-warning)" strokeWidth="1.5"/><path d="M8 5v3l2 2" stroke="var(--color-warning)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Revizyon"
          value={String(revision)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M12 2l2 2-8 8H4v-2l8-8z" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
        <StatCard
          label="Onaylanan"
          value={String(approved)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4">
          <h3 className="text-xl font-semibold tracking-tight">Basvuru Listesi</h3>
          <p className="mt-1 text-sm text-[var(--color-copy)]">Inceleme ve karar bekleyen tum basvurular.</p>
        </div>
        <DataTable
          columns={columns}
          rows={filtered}
          getRowKey={(row) => row.id}
          onRowClick={(row) => router.push(`/admin/providers/${row.id}`)}
        />
      </Panel>
    </div>
  );
}
