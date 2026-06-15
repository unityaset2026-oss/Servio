import { providerReviewQueue as mockQueue, type ProviderReviewItem } from "./mock-data";

export async function fetchProviderReviewQueue(): Promise<ProviderReviewItem[]> {
  try {
    const res = await fetch("/api/admin/providers");
    if (!res.ok) return mockQueue;
    const data = await res.json();
    if (!Array.isArray(data) || data.length === 0) return mockQueue;
    return data;
  } catch {
    return mockQueue;
  }
}

export async function fetchProviderReviewById(id: string): Promise<ProviderReviewItem | null> {
  try {
    const res = await fetch(`/api/admin/providers/${id}`);
    if (!res.ok) return mockQueue.find((item) => item.id === id) ?? null;
    return await res.json();
  } catch {
    return mockQueue.find((item) => item.id === id) ?? null;
  }
}
