"use client";

import { useMemo, useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import { hideReview, restoreReview } from "@/actions/review-actions";
import { DataTable, type Column } from "@/components/ui/data-table";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { Modal } from "@/components/ui/modal";
import { PageHeader } from "@/components/ui/page-header";
import { Pagination } from "@/components/ui/pagination";
import { Panel } from "@/components/ui/panel";
import { SearchInput } from "@/components/ui/search-input";
import { StatCard } from "@/components/ui/stat-card";
import { StatusBadge } from "@/components/ui/status-badge";
import { useToast } from "@/components/ui/toast";
import type { ReviewModerationItem, ReviewTargetFilter } from "@/lib/data/reviews";
import { cn } from "@/lib/utils/cn";

const PAGE_SIZE = 20;

type ReviewStats = {
  provider: number;
  customer: number;
  hidden: number;
  visible: number;
};

type Props = {
  reviews: ReviewModerationItem[];
  total: number;
  page: number;
  activeFilter: ReviewTargetFilter;
  stats: ReviewStats;
};

function targetLabel(targetType: ReviewModerationItem["targetType"]) {
  return targetType === "provider" ? "Provider yorumu" : "Musteri yorumu";
}

function targetTone(targetType: ReviewModerationItem["targetType"]) {
  return targetType === "provider" ? "approved" as const : "revision" as const;
}

function stars(rating: number) {
  return "★".repeat(rating).padEnd(5, "☆");
}

const columns: Column<ReviewModerationItem>[] = [
  {
    key: "targetType",
    header: "Tip",
    render: (row) => (
      <StatusBadge tone={row.hiddenAt ? "danger" : targetTone(row.targetType)}>
        {row.hiddenAt ? "Gizli" : targetLabel(row.targetType)}
      </StatusBadge>
    ),
  },
  {
    key: "job",
    header: "Is",
    render: (row) => (
      <div>
        <div className="max-w-[220px] truncate font-medium">{row.jobTitle}</div>
        <div className="mt-1 font-mono text-xs text-[var(--color-copy)]">{row.jobId.slice(0, 8)}</div>
      </div>
    ),
  },
  {
    key: "people",
    header: "Yazan / Hedef",
    render: (row) => (
      <div className="space-y-1 text-sm">
        <div><span className="text-[var(--color-copy)]">Yazan:</span> {row.reviewerName}</div>
        <div><span className="text-[var(--color-copy)]">Hedef:</span> {row.revieweeName}</div>
      </div>
    ),
  },
  {
    key: "rating",
    header: "Puan",
    render: (row) => (
      <span className="font-mono text-sm text-[var(--color-warning)]">
        {stars(row.rating)}
      </span>
    ),
  },
  {
    key: "createdAt",
    header: "Tarih",
    render: (row) => <span className="text-sm text-[var(--color-copy)]">{row.createdAt}</span>,
  },
  {
    key: "comment",
    header: "Yorum",
    render: (row) => (
      <span className="line-clamp-2 max-w-[280px] text-sm text-[var(--color-copy)]">
        {row.comment || "Yorum yok"}
      </span>
    ),
  },
];

export function ReviewModerationTable({
  reviews,
  total,
  page,
  activeFilter,
  stats,
}: Props) {
  const router = useRouter();
  const { toast } = useToast();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState<ReviewModerationItem | null>(null);
  const [note, setNote] = useState("");
  const [actionError, setActionError] = useState<string | null>(null);
  const [isPending, startTransition] = useTransition();

  const filtered = useMemo(() => {
    const query = search.trim().toLowerCase();
    if (!query) return reviews;
    return reviews.filter((review) =>
      [
        review.jobTitle,
        review.reviewerName,
        review.revieweeName,
        review.providerTitle ?? "",
        review.comment ?? "",
        review.jobId,
      ].some((value) => value.toLowerCase().includes(query)),
    );
  }, [reviews, search]);

  const filterTabs: Array<{ key: ReviewTargetFilter; label: string; count: number }> = [
    { key: "all", label: "Gorunenler", count: stats.visible },
    { key: "provider", label: "Provider yorumlari", count: stats.provider },
    { key: "customer", label: "Musteri yorumlari", count: stats.customer },
    { key: "hidden", label: "Gizlenenler", count: stats.hidden },
  ];

  function goToFilter(filter: ReviewTargetFilter) {
    router.push(`/admin/reviews?filter=${filter}&page=1`);
  }

  function goToPage(nextPage: number) {
    router.push(`/admin/reviews?filter=${activeFilter}&page=${nextPage}`);
  }

  function handleHide() {
    if (!selected) return;
    setActionError(null);
    startTransition(async () => {
      const result = await hideReview(selected.id, note);
      if (!result.success) {
        setActionError(result.error);
        toast(result.error, "error");
        return;
      }
      toast("Yorum gizlendi.", "success");
      setSelected(null);
      setNote("");
    });
  }

  function handleRestore() {
    if (!selected) return;
    setActionError(null);
    startTransition(async () => {
      const result = await restoreReview(selected.id);
      if (!result.success) {
        setActionError(result.error);
        toast(result.error, "error");
        return;
      }
      toast("Yorum tekrar gorunur yapildi.", "success");
      setSelected(null);
      setNote("");
    });
  }

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <Panel className="p-6 md:p-8">
          <PageHeader
            title="Yorum Moderasyonu"
            description="Provider ve musteri yorumlarini hedef tipine gore inceleyin, gizleyin veya tekrar yayinlayin."
            updatedAt="Simdi"
          />
        </Panel>

        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <StatCard label="Gorunen" value={String(stats.visible)} />
          <StatCard label="Provider Yorumlari" value={String(stats.provider)} />
          <StatCard label="Musteri Yorumlari" value={String(stats.customer)} />
          <StatCard label="Gizlenen" value={String(stats.hidden)} />
        </div>

        <Panel className="p-4 md:p-5">
          <div className="mb-4 flex flex-col gap-3 lg:flex-row lg:items-end lg:justify-between">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">Yorumlar</h3>
              <p className="mt-1 text-sm text-[var(--color-copy)]">
                Satira tiklayarak yorum detayini ve moderasyon aksiyonlarini acin.
              </p>
            </div>
            <div className="w-full lg:w-72">
              <SearchInput
                value={search}
                onChange={setSearch}
                placeholder="Is, kisi veya yorum ara..."
              />
            </div>
          </div>

          <div className="mb-4 flex flex-wrap gap-2">
            {filterTabs.map((tab) => (
              <button
                key={tab.key}
                type="button"
                onClick={() => goToFilter(tab.key)}
                className={cn(
                  "rounded-full border px-4 py-2 text-sm font-medium transition",
                  activeFilter === tab.key
                    ? "border-[var(--color-brand)] bg-[rgba(162,76,44,0.10)] text-[var(--color-brand-strong)]"
                    : "border-[var(--color-line)] text-[var(--color-copy)] hover:border-[var(--color-brand)] hover:text-[var(--color-brand)]",
                )}
              >
                {tab.label} ({tab.count})
              </button>
            ))}
          </div>

          <DataTable
            columns={columns}
            rows={filtered}
            getRowKey={(row) => row.id}
            onRowClick={(row) => {
              setSelected(row);
              setNote(row.moderationNote ?? "");
              setActionError(null);
            }}
            emptyMessage="Bu filtrede goruntulenecek yorum yok."
          />
          <Pagination
            currentPage={page}
            totalPages={totalPages}
            onPageChange={goToPage}
          />
        </Panel>

        <Modal
          open={!!selected}
          onClose={() => {
            setSelected(null);
            setNote("");
            setActionError(null);
          }}
          title="Yorum Detayi"
          footer={
            selected && (
              <div>
                {actionError && (
                  <div className="mb-3 rounded-xl border border-[var(--color-danger)] bg-[rgba(143,45,36,0.06)] px-3 py-2 text-xs text-[var(--color-danger)]">
                    {actionError}
                  </div>
                )}
                <div className="flex flex-col gap-3 sm:flex-row">
                  {selected.hiddenAt ? (
                    <button
                      type="button"
                      onClick={handleRestore}
                      disabled={isPending}
                      className="flex-1 rounded-full bg-[var(--color-success)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                    >
                      {isPending ? "Isleniyor..." : "Geri Al"}
                    </button>
                  ) : (
                    <button
                      type="button"
                      onClick={handleHide}
                      disabled={isPending}
                      className="flex-1 rounded-full bg-[var(--color-danger)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                    >
                      {isPending ? "Isleniyor..." : "Gizle"}
                    </button>
                  )}
                </div>
              </div>
            )
          }
        >
          {selected && (
            <div className="space-y-5">
              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">
                      {targetLabel(selected.targetType)}
                    </div>
                    <div className="mt-2 text-lg font-semibold">{stars(selected.rating)}</div>
                  </div>
                  <StatusBadge tone={selected.hiddenAt ? "danger" : "approved"}>
                    {selected.hiddenAt ? "Gizli" : "Gorunur"}
                  </StatusBadge>
                </div>
                <p className="mt-4 whitespace-pre-wrap text-sm leading-6 text-[var(--color-ink)]">
                  {selected.comment || "Yorum yazilmamis."}
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Kayit Bilgisi</div>
                <div className="mt-3 space-y-2 text-sm">
                  <InfoRow label="Is" value={selected.jobTitle} />
                  <InfoRow label="Yazan" value={selected.reviewerName} />
                  <InfoRow label="Hedef" value={selected.revieweeName} />
                  <InfoRow label="Tarih" value={selected.createdAt} />
                  {selected.hiddenAt && <InfoRow label="Gizlenme" value={selected.hiddenAt} />}
                </div>
              </div>

              {!selected.hiddenAt && (
                <label className="block">
                  <span className="text-sm font-medium text-[var(--color-ink)]">Moderasyon notu</span>
                  <textarea
                    value={note}
                    onChange={(event) => setNote(event.target.value)}
                    rows={4}
                    maxLength={500}
                    className="mt-2 w-full rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] px-4 py-3 text-sm outline-none transition focus:border-[var(--color-brand)]"
                    placeholder="Gizleme sebebi..."
                  />
                </label>
              )}

              {selected.hiddenAt && selected.moderationNote && (
                <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
                  <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Moderasyon Notu</div>
                  <p className="mt-2 text-sm leading-6">{selected.moderationNote}</p>
                </div>
              )}
            </div>
          )}
        </Modal>
      </div>
    </ErrorBoundary>
  );
}

function InfoRow({ label, value }: { label: string; value: string }) {
  return (
    <div className="flex justify-between gap-4">
      <span className="text-[var(--color-copy)]">{label}</span>
      <span className="text-right font-medium">{value}</span>
    </div>
  );
}
