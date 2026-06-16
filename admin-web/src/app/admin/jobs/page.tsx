import { getJobs } from "@/lib/data/jobs";
import { JobTable } from "./job-table";

type Props = {
  searchParams: Promise<{ page?: string }>;
};

export default async function JobsPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: jobs, total } = await getJobs(page);

  return <JobTable jobs={jobs} total={total} page={page} />;
}
