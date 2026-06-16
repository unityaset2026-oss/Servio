import { AdminShell } from "@/components/layout/admin-shell";
import { requireAdminAccess } from "@/lib/auth/admin-access";

export default async function AdminLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const state = await requireAdminAccess();

  return (
    <AdminShell
      profile={state.kind === "authorized" ? state.profile : null}
      showSetupBanner={state.kind === "setup"}
    >
      {children}
    </AdminShell>
  );
}
