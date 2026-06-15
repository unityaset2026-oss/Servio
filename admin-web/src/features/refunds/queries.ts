import { refunds as mockRefunds, type RefundItem } from "./mock-data";

export async function fetchRefunds(): Promise<RefundItem[]> {
  try {
    const res = await fetch("/api/admin/refunds");
    if (!res.ok) return mockRefunds;
    const data = await res.json();
    if (!Array.isArray(data) || data.length === 0) return mockRefunds;
    return data;
  } catch {
    return mockRefunds;
  }
}
