import { jobs as mockJobs, type JobItem } from "./mock-data";

export async function fetchJobs(): Promise<JobItem[]> {
  try {
    const res = await fetch("/api/admin/jobs");
    if (!res.ok) return mockJobs;
    const data = await res.json();
    if (!Array.isArray(data) || data.length === 0) return mockJobs;
    return data;
  } catch {
    return mockJobs;
  }
}
