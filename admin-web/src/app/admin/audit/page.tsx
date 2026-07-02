import { getAdminAuditLogs } from "@/lib/data/admin-audit";
import { AuditLogTable } from "./audit-log-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function AuditLogPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: logs, total } = await getAdminAuditLogs(page);

  return <AuditLogTable logs={logs} total={total} page={page} />;
}
