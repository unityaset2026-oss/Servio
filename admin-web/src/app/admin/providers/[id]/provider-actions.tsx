"use client";

import { useState } from "react";
import {
  approveProvider,
  rejectProvider,
  requestRevisionProvider,
} from "@/actions/provider-actions";
import { useToast } from "@/components/ui/toast";

type Props = {
  providerId: string;
};

export function ProviderActions({ providerId }: Props) {
  const { toast } = useToast();
  const [loading, setLoading] = useState<"approve" | "reject" | "revision" | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [revisionNote, setRevisionNote] = useState("");
  const [showNoteInput, setShowNoteInput] = useState<"reject" | "revision" | null>(null);

  async function handleApprove() {
    setLoading("approve");
    setError(null);
    const result = await approveProvider(providerId);
    if (result.success) {
      toast("Hizmet veren onaylandi.", "success");
      if (result.warning) toast(result.warning, "info");
    } else {
      setError(result.error);
      toast(result.error, "error");
    }
    setLoading(null);
  }

  async function handleReject() {
    if (showNoteInput !== "reject") {
      setShowNoteInput("reject");
      return;
    }
    setLoading("reject");
    setError(null);
    const result = await rejectProvider(providerId, revisionNote);
    if (result.success) {
      toast("Basvuru reddedildi.", "success");
      if (result.warning) toast(result.warning, "info");
    } else {
      setError(result.error);
      toast(result.error, "error");
    }
    setLoading(null);
    setShowNoteInput(null);
    setRevisionNote("");
  }

  async function handleRevision() {
    if (showNoteInput !== "revision") {
      setShowNoteInput("revision");
      return;
    }
    setLoading("revision");
    setError(null);
    const result = await requestRevisionProvider(providerId, revisionNote);
    if (result.success) {
      toast("Revizyon talebi gonderildi.", "success");
      if (result.warning) toast(result.warning, "info");
    } else {
      setError(result.error);
      toast(result.error, "error");
    }
    setLoading(null);
    setShowNoteInput(null);
    setRevisionNote("");
  }

  return (
    <div>
      {error && (
        <div className="mb-4 rounded-xl border border-[var(--color-danger)] bg-[rgba(143,45,36,0.06)] px-4 py-3 text-sm text-[var(--color-danger)]">
          {error}
        </div>
      )}

      {showNoteInput && (
        <div className="mb-4">
          <label className="text-sm font-medium text-[var(--color-ink)]">
            {showNoteInput === "reject" ? "Red sebebi" : "Revizyon notu"}
          </label>
          <textarea
            className="mt-2 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-4 py-3 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)]"
            rows={3}
            placeholder="Aciklama girin..."
            value={revisionNote}
            onChange={(e) => setRevisionNote(e.target.value)}
          />
          <div className="mt-2 flex gap-2">
            <button
              type="button"
              className="rounded-full bg-[var(--color-copy)] px-4 py-1.5 text-xs font-medium text-white transition hover:opacity-90"
              onClick={() => {
                setShowNoteInput(null);
                setRevisionNote("");
              }}
            >
              Iptal
            </button>
          </div>
        </div>
      )}

      <div className="grid gap-3">
        <button
          type="button"
          className="rounded-full bg-[var(--color-success)] px-5 py-3 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
          onClick={handleApprove}
          disabled={loading !== null}
        >
          {loading === "approve" ? "Isleniyor..." : "Onayla"}
        </button>
        <button
          type="button"
          className="rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)] disabled:opacity-50"
          onClick={handleRevision}
          disabled={loading !== null}
        >
          {loading === "revision" ? "Isleniyor..." : "Revizyon iste"}
        </button>
        <button
          type="button"
          className="rounded-full bg-[var(--color-danger)] px-5 py-3 text-sm font-semibold text-white transition hover:opacity-90 disabled:opacity-50"
          onClick={handleReject}
          disabled={loading !== null}
        >
          {loading === "reject" ? "Isleniyor..." : "Reddet"}
        </button>
      </div>
    </div>
  );
}
