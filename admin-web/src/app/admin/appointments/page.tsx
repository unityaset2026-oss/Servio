import { getAppointments } from "@/lib/data/appointments";
import { AppointmentTable } from "./appointment-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function AppointmentsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: appointments, total } = await getAppointments(page);
  return <AppointmentTable appointments={appointments} total={total} page={page} />;
}
