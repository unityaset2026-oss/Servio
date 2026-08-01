import { requireAdminAccess } from "@/lib/auth/admin-access";

export default async function SrvLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  await requireAdminAccess();
  return <>{children}</>;
}
