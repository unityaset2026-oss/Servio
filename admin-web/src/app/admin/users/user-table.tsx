"use client";

import { useState, useMemo } from "react";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { StatusBadge } from "@/components/ui/status-badge";
import { Modal } from "@/components/ui/modal";
import { SearchInput } from "@/components/ui/search-input";
import { type UserItem, type UserRole, userStatusTone, userStatusLabel } from "@/types/admin-domain";
import { setUserStatus } from "@/actions/user-actions";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { useRouter } from "next/navigation";
import { useToast } from "@/components/ui/toast";
import { Pagination } from "@/components/ui/pagination";

function roleLabel(role: UserRole): string {
  switch (role) {
    case "musteri": return "Musteri";
    case "hizmet_veren": return "Hizmet Veren";
    case "admin": return "Admin";
  }
}

const columns: Column<UserItem>[] = [
  {
    key: "fullName",
    header: "Ad Soyad",
    render: (row) => <span className="font-medium">{row.fullName}</span>,
  },
  {
    key: "email",
    header: "E-posta",
    render: (row) => <span className="text-[var(--color-copy)]">{row.email}</span>,
  },
  {
    key: "role",
    header: "Rol",
    render: (row) => (
      <span className="inline-flex rounded-full bg-[rgba(162,76,44,0.08)] px-2.5 py-0.5 text-xs font-medium text-[var(--color-brand)]">
        {roleLabel(row.role)}
      </span>
    ),
  },
  {
    key: "registeredAt",
    header: "Kayit",
    render: (row) => <span className="text-[var(--color-copy)]">{row.registeredAt}</span>,
  },
  {
    key: "status",
    header: "Durum",
    render: (row) => <StatusBadge tone={userStatusTone(row.status)}>{userStatusLabel(row.status)}</StatusBadge>,
  },
];

const PAGE_SIZE = 20;

type UserTableProps = {
  users: UserItem[];
  total: number;
  page: number;
};

export function UserTable({ users, total, page }: UserTableProps) {
  const router = useRouter();
  const { toast } = useToast();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const [selected, setSelected] = useState<UserItem | null>(null);
  const [search, setSearch] = useState("");
  const [processing, setProcessing] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const [adminNote, setAdminNote] = useState("");

  const filtered = useMemo(() => {
    if (!search.trim()) return users;
    const q = search.toLowerCase();
    return users.filter(
      (u) =>
        u.fullName.toLowerCase().includes(q) ||
        u.email.toLowerCase().includes(q) ||
        u.city.toLowerCase().includes(q) ||
        u.id.toLowerCase().includes(q),
    );
  }, [users, search]);

  const stats = useMemo(() => {
    const active = users.filter((u) => u.status === "active").length;
    const hizmetVeren = users.filter((u) => u.role === "hizmet_veren").length;
    const musteri = users.filter((u) => u.role === "musteri").length;
    return { active, hizmetVeren, musteri };
  }, [users]);

  async function handleSetStatus(isActive: boolean) {
    if (!selected) return;
    setProcessing(true);
    setActionError(null);
    const result = await setUserStatus(selected.id, isActive, adminNote);
    if (!result.success) {
      setActionError(result.error);
      toast(result.error, "error");
    } else {
      toast(isActive ? "Kullanici aktif edildi." : "Kullanici askiya alindi.", "success");
      setSelected(null);
      setAdminNote("");
    }
    setProcessing(false);
  }

  return (
    <ErrorBoundary>
      <div className="space-y-4">
        <Panel className="p-6 md:p-8">
          <PageHeader
            title="Kullanici Yonetimi"
          description="Tum kullanicilar, roller ve hesap durumlari."
          updatedAt="Bugun 12:00"
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard
          label="Toplam Kullanici"
          value={String(total)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="6" cy="5" r="3" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M1 14c0-2.8 2.2-5 5-5 2.8 0 5 2.2 5 5" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
          trend={{ value: "+18 bu ay", direction: "up" }}
        />
        <StatCard
          label="Aktif Kullanici"
          value={String(stats.active)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M12 5l-5 5-3-3" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
          }
        />
        <StatCard
          label="Hizmet Veren"
          value={String(stats.hizmetVeren)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="3" width="12" height="10" rx="1.5" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M6 8h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
        <StatCard
          label="Musteri"
          value={String(stats.musteri)}
          icon={
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="5" r="3" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M2 14c0-3.3 2.7-6 6-6s6 2.7 6 6" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>
          }
        />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Kullanicilar</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Tum kayitli kullanicilarin listesi. Detay goruntulemek icin satira tiklayin.</p>
          </div>
          <div className="w-full sm:w-64">
            <SearchInput
              value={search}
              onChange={setSearch}
              placeholder="Isim, e-posta veya sehir..."
            />
          </div>
        </div>
        <DataTable
          columns={columns}
          rows={filtered}
          getRowKey={(row) => row.id}
          onRowClick={(row) => {
            setSelected(row);
            setActionError(null);
            setAdminNote("");
          }}
          emptyMessage="Aramanizla eslesen kullanici bulunamadi."
        />
        <Pagination
          currentPage={page}
          totalPages={totalPages}
          onPageChange={(p) => router.push(`/admin/users?page=${p}`)}
        />
      </Panel>

      <Modal
        open={!!selected}
        onClose={() => {
          setSelected(null);
          setActionError(null);
          setAdminNote("");
        }}
        title="Kullanici Detayi"
        footer={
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
            <div className="flex gap-3">
              <button
                className="flex-1 rounded-full bg-[var(--color-success)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                onClick={() => handleSetStatus(true)}
                disabled={processing}
              >
                {processing ? "Isleniyor..." : "Aktif Et"}
              </button>
              <button
                className="flex-1 rounded-full bg-[var(--color-danger)] px-4 py-2.5 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
                onClick={() => handleSetStatus(false)}
                disabled={processing}
              >
                {processing ? "Isleniyor..." : "Askida"}
              </button>
            </div>
          </div>
        }
      >
        {selected && (
          <div className="space-y-5">
            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Profil Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Ad Soyad</span><span className="font-medium">{selected.fullName}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">E-posta</span><span>{selected.email}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Telefon</span><span>{selected.phone}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Sehir</span><span>{selected.city}</span></div>
              </div>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Hesap Bilgisi</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Rol</span><span>{roleLabel(selected.role)}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Durum</span><StatusBadge tone={userStatusTone(selected.status)}>{userStatusLabel(selected.status)}</StatusBadge></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Kayit Tarihi</span><span>{selected.registeredAt}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Son Giris</span><span>{selected.lastLogin}</span></div>
              </div>
            </div>

            <div className="rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel)] p-4">
              <div className="text-xs tracking-[0.6px] uppercase text-[var(--color-copy)]">Aktivite</div>
              <div className="mt-3 space-y-2 text-sm">
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Toplam Is</span><span className="font-medium">{selected.totalJobs}</span></div>
                <div className="flex justify-between"><span className="text-[var(--color-copy)]">Toplam Harcama</span><span className="font-mono">{new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY", minimumFractionDigits: 0 }).format(selected.totalSpent)}</span></div>
              </div>
            </div>
          </div>
        )}
      </Modal>
    </div>
    </ErrorBoundary>
  );
}
