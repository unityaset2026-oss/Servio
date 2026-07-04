"use client";

import { useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { DataTable, type Column } from "@/components/ui/data-table";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { Modal } from "@/components/ui/modal";
import { PageHeader } from "@/components/ui/page-header";
import { Pagination } from "@/components/ui/pagination";
import { Panel } from "@/components/ui/panel";
import { SearchInput } from "@/components/ui/search-input";
import { StatusBadge } from "@/components/ui/status-badge";
import type { AdminAuditLogItem } from "@/lib/data/admin-audit";

const PAGE_SIZE = 20;

function actionLabel(action: string): string {
  return action
    .split("_")
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(" ");
}

function targetLabel(log: AdminAuditLogItem): string {
  return log.targetLabel || log.targetId || "-";
}

function formatJson(value: Record<string, unknown> | null): string {
  if (!value) return "-";
  return JSON.stringify(value, null, 2);
}

const columns: Column<AdminAuditLogItem>[] = [
  {
    key: "createdAt",
    header: "Tarih",
    render: (row) => (
      <span className="text-xs text-[var(--color-copy)]">{row.createdAt}</span>
    ),
  },
  {
    key: "action",
    header: "Aksiyon",
    render: (row) => (
      <span className="font-medium">{actionLabel(row.action)}</span>
    ),
  },
  {
    key: "targetType",
    header: "Hedef",
    render: (row) => (
      <div>
        <StatusBadge tone="pending">{row.targetType}</StatusBadge>
        <div className="mt-1 max-w-48 truncate text-xs text-[var(--color-copy)]">
          {targetLabel(row)}
        </div>
      </div>
    ),
  },
  {
    key: "actorName",
    header: "Admin",
    render: (row) => (
      <div>
        <div className="font-medium">{row.actorName}</div>
        <div className="text-xs text-[var(--color-copy)]">{row.actorEmail}</div>
      </div>
    ),
  },
  {
    key: "note",
    header: "Not",
    render: (row) => (
      <span className="line-clamp-2 text-sm text-[var(--color-copy)]">
        {row.note || "-"}
      </span>
    ),
  },
];

type AuditLogTableProps = {
  logs: AdminAuditLogItem[];
  total: number;
  page: number;
};

export function AuditLogTable({ logs, total, page }: AuditLogTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState<AdminAuditLogItem | null>(null);

  const filtered = useMemo(() => {
    if (!search.trim()) return logs;
    const q = search.toLowerCase();
    return logs.filter((log) =>
      log.action.toLowerCase().includes(q) ||
      log.targetType.toLowerCase().includes(q) ||
      (log.targetId || "").toLowerCase().includes(q) ||
      (log.targetLabel || "").toLowerCase().includes(q) ||
      log.actorName.toLowerCase().includes(q) ||
      log.actorEmail.toLowerCase().includes(q) ||
      (log.note || "").toLowerCase().includes(q),
    );
  }, [logs, search]);

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <Panel className="p-6 md:p-8">
          <PageHeader
            title="Audit Log"
            description="Admin aksiyonlarinin actor, hedef, not ve state izleri."
            updatedAt="Canli kayit"
          />
        </Panel>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">
                Kayitlar
              </h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Satira tiklayarak state detaylarini goruntuleyin.
              </p>
            </div>
            <div className="w-full sm:w-72">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="Aksiyon, hedef, admin..."
              />
            </div>
          </div>

          <DataTable
            columns={columns}
            rows={filtered}
            getRowKey={(row) => row.id}
            onRowClick={(row) => setSelected(row)}
            emptyMessage="Audit kaydi bulunamadi."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={(p) => router.push(`/admin/audit?page=${p}`)}
          />
        </Panel>

        <Modal
          open={selected !== null}
          onClose={() => setSelected(null)}
          title="Audit Detayi"
          footer={
            <button
              type="button"
              onClick={() => setSelected(null)}
              className="w-full rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]"
            >
              Kapat
            </button>
          }
        >
          {selected && (
            <div className="space-y-4">
              <InfoRow label="Aksiyon" value={actionLabel(selected.action)} />
              <InfoRow label="Hedef" value={`${selected.targetType} / ${targetLabel(selected)}`} />
              <InfoRow label="Admin" value={`${selected.actorName} (${selected.actorEmail})`} />
              <InfoRow label="Tarih" value={selected.createdAt} />
              <InfoRow label="Not" value={selected.note || "-"} />

              <StateBlock title="Onceki State" value={formatJson(selected.beforeState)} />
              <StateBlock title="Sonraki State" value={formatJson(selected.afterState)} />
            </div>
          )}
        </Modal>
      </div>
    </ErrorBoundary>
  );
}

function InfoRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] p-3">
      <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">
        {label}
      </div>
      <div className="mt-1 break-words text-sm font-medium">{value}</div>
    </div>
  );
}

function StateBlock({ title, value }: { title: string; value: string }) {
  return (
    <div className="rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] p-3">
      <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">
        {title}
      </div>
      <pre className="mt-2 max-h-56 overflow-auto whitespace-pre-wrap break-words rounded-lg bg-[var(--color-panel-strong)] p-3 text-xs text-[var(--color-copy)]">
        {value}
      </pre>
    </div>
  );
}
