"use client";

import { useState } from "react";
import { Modal } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";
import {
  approveTransaction,
  cancelTransaction,
  freezeWallet,
  unfreezeWallet,
  removeCampaignAction,
  cancelPromotionAction,
} from "@/actions/srv-actions";

type ActionType =
  | "approve"
  | "cancel"
  | "freeze"
  | "unfreeze"
  | "remove_campaign"
  | "cancel_promotion";

type SrvActionModalProps = {
  open: boolean;
  onClose: () => void;
  actionType: ActionType;
  itemId: string;
  itemLabel: string;
};

export function SrvActionModal({
  open,
  onClose,
  actionType,
  itemId,
  itemLabel,
}: SrvActionModalProps) {
  const { toast } = useToast();
  const [loading, setLoading] = useState(false);
  const [adminNote, setAdminNote] = useState("");

  const config = getActionConfig(actionType);

  async function handleConfirm() {
    const trimmedNote = adminNote.trim();
    if (!trimmedNote) {
      toast("Admin notu zorunludur.", "error");
      return;
    }

    setLoading(true);
    try {
      let result: { success: boolean; error?: string };
      switch (actionType) {
        case "approve":
          result = await approveTransaction(itemId, trimmedNote);
          break;
        case "cancel":
          result = await cancelTransaction(itemId, trimmedNote);
          break;
        case "freeze":
          result = await freezeWallet(itemId, trimmedNote);
          break;
        case "unfreeze":
          result = await unfreezeWallet(itemId, trimmedNote);
          break;
        case "remove_campaign":
          result = await removeCampaignAction(itemId, trimmedNote);
          break;
        case "cancel_promotion":
          result = await cancelPromotionAction(itemId, trimmedNote);
          break;
      }

      if (result.success) {
        toast(config.successMessage, "success");
      } else {
        toast(result.error || "Islem basarisiz.", "error");
      }
      onClose();
      setAdminNote("");
    } catch {
      toast("Beklenmeyen bir hata olustu.", "error");
    } finally {
      setLoading(false);
    }
  }

  return (
    <Modal
      open={open}
      onClose={() => {
        onClose();
        setAdminNote("");
      }}
      title={config.title}
      footer={
        <div className="flex gap-3">
          <button
            type="button"
            onClick={() => {
              onClose();
              setAdminNote("");
            }}
            className="flex-1 rounded-full border border-[var(--color-line)] px-5 py-3 text-sm font-medium text-[var(--color-copy)] transition hover:border-[var(--color-ink)] hover:text-[var(--color-ink)]"
          >
            Iptal
          </button>
          <button
            type="button"
            onClick={handleConfirm}
            disabled={loading}
            className="flex-1 rounded-full px-5 py-3 text-sm font-semibold text-white transition disabled:opacity-50"
            style={{ backgroundColor: config.color }}
          >
            {loading ? "Isleniyor..." : config.confirmLabel}
          </button>
        </div>
      }
    >
      <div className="space-y-4">
        <p className="text-sm text-[var(--color-copy)]">
          {config.description}
          <span className="font-medium text-[var(--color-ink)]">
            &quot;{itemLabel}&quot;
          </span>
        </p>

        <div>
          <label className="text-sm font-medium text-[var(--color-ink)]">
            Admin Notu
          </label>
          <textarea
            className="mt-2 w-full rounded-xl border border-[var(--color-line)] bg-[var(--color-panel)] px-4 py-3 text-sm text-[var(--color-ink)] placeholder:text-[var(--color-copy)]"
            rows={3}
            placeholder="Islem gerekcesini yazin..."
            value={adminNote}
            onChange={(e) => setAdminNote(e.target.value)}
          />
        </div>
      </div>
    </Modal>
  );
}

function getActionConfig(actionType: ActionType) {
  switch (actionType) {
    case "approve":
      return {
        title: "Islemi Onayla",
        description: "Bu islemi onaylamak uzere oldugunuzu dogrulayin:",
        confirmLabel: "Onayla",
        color: "var(--color-success)",
        successMessage: "Islem onaylandi.",
      };
    case "cancel":
      return {
        title: "Islemi Iptal Et",
        description: "Bu islemi iptal etmek uzere oldugunuzu dogrulayin:",
        confirmLabel: "Iptal Et",
        color: "var(--color-danger)",
        successMessage: "Islem iptal edildi.",
      };
    case "freeze":
      return {
        title: "Cuzdani Dondur",
        description: "Bu cuzdani dondurmak uzere oldugunuzu dogrulayin:",
        confirmLabel: "Dondur",
        color: "var(--color-warning)",
        successMessage: "Cuzdan donduruldu.",
      };
    case "unfreeze":
      return {
        title: "Cuzdan Coz",
        description:
          "Bu cuzdanin dondurulmasini kaldirmak uzere oldugunuzu dogrulayin:",
        confirmLabel: "Coz",
        color: "var(--color-success)",
        successMessage: "Cuzdan cozuldu.",
      };
    case "remove_campaign":
      return {
        title: "Kampanyayi Kaldir",
        description:
          "Bu kampanyayi kaldirmak uzere oldugunuzu dogrulayin:",
        confirmLabel: "Kaldir",
        color: "var(--color-danger)",
        successMessage: "Kampanya kaldirildi.",
      };
    case "cancel_promotion":
      return {
        title: "Reklami Iptal Et",
        description: "Bu reklami iptal etmek uzere oldugunuzu dogrulayin:",
        confirmLabel: "Iptal Et",
        color: "var(--color-danger)",
        successMessage: "Reklam iptal edildi.",
      };
  }
}
