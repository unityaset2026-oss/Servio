"use client";

import { useState, useMemo, useRef } from "react";
import { useRouter } from "next/navigation";
import { Panel } from "@/components/ui/panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatCard } from "@/components/ui/stat-card";
import { DataTable, type Column } from "@/components/ui/data-table";
import { Modal } from "@/components/ui/modal";
import { SearchInput } from "@/components/ui/search-input";
import { Pagination } from "@/components/ui/pagination";
import { ErrorBoundary } from "@/components/ui/error-boundary";
import { useToast } from "@/components/ui/toast";
import { type CategoryItem } from "@/lib/data/categories";
import { createCategory, updateCategory } from "@/actions/category-actions";

function slugify(text: string): string {
  const trMap: Record<string, string> = {
    ç: "c", Ç: "c",
    ğ: "g", Ğ: "g",
    ı: "i", İ: "i",
    ö: "o", Ö: "o",
    ş: "s", Ş: "s",
    ü: "u", Ü: "u",
  };
  return text
    .replace(/[çÇğĞıİöÖşŞüÜ]/g, (ch) => trMap[ch] || ch)
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

const columns: Column<CategoryItem>[] = [
  { key: "name", header: "Kategori", render: (row) => <span className="font-medium">{row.name}</span> },
  { key: "slug", header: "Slug", render: (row) => <span className="font-mono text-xs text-[var(--color-copy)]">{row.slug}</span> },
  { key: "sortOrder", header: "Sira", render: (row) => <span className="text-[var(--color-copy)]">{row.sortOrder}</span> },
  {
    key: "isActive",
    header: "Durum",
    render: (row) => (
      <span className={`text-xs font-medium ${row.isActive ? "text-[var(--color-success)]" : "text-[var(--color-copy)]"}`}>
        {row.isActive ? "Aktif" : "Pasif"}
      </span>
    ),
  },
  { key: "createdAt", header: "Olusturma", render: (row) => <span className="text-[var(--color-copy)]">{row.createdAt}</span> },
];

const PAGE_SIZE = 20;

type CategoryFormData = {
  name: string;
  slug: string;
  icon: string;
  description: string;
  sortOrder: number;
};

const emptyForm: CategoryFormData = {
  name: "",
  slug: "",
  icon: "",
  description: "",
  sortOrder: 0,
};

type CategoryTableProps = {
  categories: CategoryItem[];
  total: number;
  page: number;
};

export function CategoryTable({ categories, total, page }: CategoryTableProps) {
  const router = useRouter();
  const totalPages = Math.ceil(total / PAGE_SIZE);
  const { toast } = useToast();
  const [search, setSearch] = useState("");
  const [processing, setProcessing] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const [editing, setEditing] = useState<CategoryItem | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [showCreate, setShowCreate] = useState(false);

  const filtered = useMemo(() => {
    if (!search.trim()) return categories;
    const q = search.toLowerCase();
    return categories.filter(
      (c) =>
        c.name.toLowerCase().includes(q) ||
        c.slug.toLowerCase().includes(q) ||
        c.description.toLowerCase().includes(q),
    );
  }, [categories, search]);

  const stats = useMemo(() => {
    const active = categories.filter((c) => c.isActive).length;
    const passive = categories.filter((c) => !c.isActive).length;
    return { active, passive };
  }, [categories]);

  function openCreate() {
    setForm(emptyForm);
    setActionError(null);
    setShowCreate(true);
  }

  function openEdit(cat: CategoryItem) {
    setForm({
      name: cat.name,
      slug: cat.slug,
      icon: cat.icon,
      description: cat.description,
      sortOrder: cat.sortOrder,
    });
    setActionError(null);
    setEditing(cat);
  }

  function resetModals() {
    setShowCreate(false);
    setEditing(null);
    setActionError(null);
  }

  async function handleCreate() {
    if (!form.name.trim() || !form.slug.trim()) {
      setActionError("Kategori adi ve slug zorunludur.");
      return;
    }
    setProcessing(true);
    setActionError(null);
    const result = await createCategory({
      name: form.name.trim(),
      slug: form.slug.trim(),
      icon: form.icon.trim() || undefined,
      description: form.description.trim() || undefined,
      sortOrder: form.sortOrder,
    });
    if (result.success) {
      toast("Kategori olusturuldu.", "success");
      resetModals();
    } else {
      setActionError(result.error);
      toast(result.error, "error");
    }
    setProcessing(false);
  }

  async function handleUpdate() {
    if (!editing) return;
    if (!form.name.trim() || !form.slug.trim()) {
      setActionError("Kategori adi ve slug zorunludur.");
      return;
    }
    setProcessing(true);
    setActionError(null);
    const result = await updateCategory(editing.id, {
      name: form.name.trim(),
      slug: form.slug.trim(),
      icon: form.icon.trim() || undefined,
      description: form.description.trim() || undefined,
      sortOrder: form.sortOrder,
    });
    if (result.success) {
      toast("Kategori guncellendi.", "success");
      resetModals();
    } else {
      setActionError(result.error);
      toast(result.error, "error");
    }
    setProcessing(false);
  }

  async function handleToggleActive(cat: CategoryItem) {
    setProcessing(true);
    const result = await updateCategory(cat.id, { isActive: !cat.isActive });
    if (result.success) {
      toast(cat.isActive ? "Kategori pasif yapildi." : "Kategori aktif yapildi.", "success");
    } else {
      toast(result.error, "error");
    }
    setProcessing(false);
  }

  return (
    <ErrorBoundary>
    <div className="space-y-4">
      <Panel className="p-6 md:p-8">
        <PageHeader
          title="Kategoriler"
          description="Hizmet kategorilerini yonetin. Ekleyin, duzenleyin, aktif/pasif yapin."
          updatedAt="Bugun 12:00"
          actions={
            <button
              onClick={openCreate}
              className="rounded-full bg-[var(--color-brand)] px-4 py-2 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)]"
            >
              + Yeni Kategori
            </button>
          }
        />
      </Panel>

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Toplam Kategori" value={String(total)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><rect x="2" y="2" width="12" height="12" rx="2" stroke="var(--color-brand)" strokeWidth="1.5"/><path d="M5 6h6M5 9h4" stroke="var(--color-brand)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
        <StatCard label="Aktif" value={String(stats.active)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M3 8l3 3 7-7" stroke="var(--color-success)" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>} />
        <StatCard label="Pasif" value={String(stats.passive)} icon={<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><circle cx="8" cy="8" r="6" stroke="var(--color-copy)" strokeWidth="1.5"/><path d="M5 5l6 6M11 5l-6 6" stroke="var(--color-copy)" strokeWidth="1.5" strokeLinecap="round"/></svg>} />
      </div>

      <Panel className="p-4 md:p-5">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h3 className="text-xl font-semibold tracking-tight">Kategori Listesi</h3>
            <p className="mt-1 text-sm text-[var(--color-copy)]">Duzenlemek icin satira tiklayin, sagdaki butonla aktif/pasif yapin.</p>
          </div>
          <div className="w-full sm:w-64">
            <SearchInput value={search} onChange={setSearch} placeholder="Isim veya slug ara..." />
          </div>
        </div>
        <DataTable
          columns={columns}
          rows={filtered}
          getRowKey={(row) => row.id}
          onRowClick={(row) => openEdit(row)}
          emptyMessage="Aramanizla eslesen kategori bulunamadi."
        />
        <Pagination currentPage={page} totalPages={totalPages} onPageChange={(p) => router.push(`/admin/categories?page=${p}`)} />
      </Panel>

      {/* Create Modal */}
      <Modal
        open={showCreate}
        onClose={resetModals}
        title="Yeni Kategori"
        footer={
          <div className="flex gap-3">
            <button onClick={resetModals} className="flex-1 rounded-full border border-[var(--color-line)] px-4 py-2.5 text-sm font-semibold text-[var(--color-copy)] transition hover:text-[var(--color-ink)]">Iptal</button>
            <button onClick={handleCreate} disabled={processing} className="flex-1 rounded-full bg-[var(--color-brand)] px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)] disabled:opacity-50">{processing ? "Kaydediliyor..." : "Olustur"}</button>
          </div>
        }
      >
        <CategoryForm form={form} setForm={setForm} error={actionError} />
      </Modal>

      {/* Edit Modal */}
      <Modal
        open={!!editing}
        onClose={resetModals}
        title="Kategori Duzenle"
        footer={
          <div className="flex gap-3">
            <button
              onClick={() => editing && handleToggleActive(editing)}
              disabled={processing}
              className={`rounded-full px-4 py-2.5 text-sm font-semibold transition disabled:opacity-50 ${
                editing?.isActive
                  ? "bg-[rgba(143,45,36,0.12)] text-[var(--color-danger)] hover:bg-[rgba(143,45,36,0.18)]"
                  : "bg-[rgba(51,107,79,0.12)] text-[var(--color-success)] hover:bg-[rgba(51,107,79,0.18)]"
              }`}
            >
              {editing?.isActive ? "Pasif Yap" : "Aktif Yap"}
            </button>
            <div className="flex-1" />
            <button onClick={resetModals} className="rounded-full border border-[var(--color-line)] px-4 py-2.5 text-sm font-semibold text-[var(--color-copy)] transition hover:text-[var(--color-ink)]">Iptal</button>
            <button onClick={handleUpdate} disabled={processing} className="rounded-full bg-[var(--color-brand)] px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)] disabled:opacity-50">{processing ? "Kaydediliyor..." : "Guncelle"}</button>
          </div>
        }
      >
        <CategoryForm form={form} setForm={setForm} error={actionError} isEditing />
      </Modal>
    </div>
    </ErrorBoundary>
  );
}

function CategoryForm({
  form,
  setForm,
  error,
  isEditing = false,
}: {
  form: CategoryFormData;
  setForm: (f: CategoryFormData) => void;
  error: string | null;
  isEditing?: boolean;
}) {
  const manualSlug = useRef(false);

  function handleNameChange(name: string) {
    if (!manualSlug.current && !isEditing) {
      setForm({ ...form, name, slug: slugify(name) });
    } else {
      setForm({ ...form, name });
    }
  }

  function handleSlugChange(slug: string) {
    manualSlug.current = true;
    setForm({ ...form, slug });
  }

  return (
    <div className="space-y-4">
      {error && (
        <div className="rounded-xl border border-[var(--color-danger)] bg-[rgba(143,45,36,0.06)] px-3 py-2 text-xs text-[var(--color-danger)]">
          {error}
        </div>
      )}
      <div>
        <label className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">Kategori Adi</label>
        <input
          type="text"
          value={form.name}
          onChange={(e) => handleNameChange(e.target.value)}
          className="mt-1 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2.5 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)] focus:border-[var(--color-brand)] focus:outline-none"
          placeholder="Orn: Ev Temizligi"
        />
      </div>
      <div>
        <label className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">Slug</label>
        <input
          type="text"
          value={form.slug}
          onChange={(e) => handleSlugChange(e.target.value)}
          className="mt-1 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2.5 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)] focus:border-[var(--color-brand)] focus:outline-none font-mono"
          placeholder="Orn: ev-temizligi"
        />
      </div>
      <div>
        <label className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">Icon (emoji)</label>
        <input
          type="text"
          value={form.icon}
          onChange={(e) => setForm({ ...form, icon: e.target.value })}
          className="mt-1 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2.5 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)] focus:border-[var(--color-brand)] focus:outline-none"
          placeholder="Orn: 🧹"
        />
      </div>
      <div>
        <label className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">Aciklama</label>
        <textarea
          value={form.description}
          onChange={(e) => setForm({ ...form, description: e.target.value })}
          rows={2}
          className="mt-1 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2.5 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)] focus:border-[var(--color-brand)] focus:outline-none"
          placeholder="Kisa aciklama..."
        />
      </div>
      <div>
        <label className="text-xs font-semibold tracking-[0.6px] uppercase text-[var(--color-copy)]">Sira Numarasi</label>
        <input
          type="number"
          value={form.sortOrder}
          onChange={(e) => setForm({ ...form, sortOrder: Number(e.target.value) })}
          className="mt-1 w-24 rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-3 py-2.5 text-sm text-[var(--color-ink)] focus:border-[var(--color-brand)] focus:outline-none"
        />
      </div>
    </div>
  );
}
