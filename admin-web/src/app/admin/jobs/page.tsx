import { getJobs } from "@/lib/data/jobs";
import { JobTable } from "./job-table";

export default async function JobsPage() {
  const jobs = await getJobs();
  return <JobTable jobs={jobs} />;
}
