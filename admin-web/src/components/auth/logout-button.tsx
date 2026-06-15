"use client";

import { useRouter } from "next/navigation";
import { getSupabaseBrowserClient } from "@/lib/supabase/browser";

export function LogoutButton() {
  const router = useRouter();

  async function handleLogout() {
    const supabase = getSupabaseBrowserClient();

    if (!supabase) {
      router.push("/admin/login");
      return;
    }

    await supabase.auth.signOut();
    router.push("/admin/login");
    router.refresh();
  }

  return (
    <button
      type="button"
      onClick={handleLogout}
      className="rounded-full border border-[var(--color-line)] px-4 py-2 text-sm font-medium text-[var(--color-copy)] transition hover:border-[var(--color-brand)] hover:text-[var(--color-brand)]"
    >
      Çıkış yap
    </button>
  );
}
