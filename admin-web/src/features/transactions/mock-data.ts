export type TransactionStatus = "successful" | "pending" | "failed" | "refunded";

export type TransactionItem = {
  id: string;
  userId: string;
  userName: string;
  amount: number;
  commission: number;
  status: TransactionStatus;
  date: string;
  jobId: string;
  paymentMethod: string;
};

export const transactions: TransactionItem[] = [
  {
    id: "txn-1001",
    userId: "usr-201",
    userName: "Ahmet Yilmaz",
    amount: 1250.0,
    commission: 125.0,
    status: "successful",
    date: "2026-06-15 10:30",
    jobId: "job-401",
    paymentMethod: "Kredi Karti",
  },
  {
    id: "txn-1002",
    userId: "usr-202",
    userName: "Zeynep Kaya",
    amount: 850.0,
    commission: 85.0,
    status: "successful",
    date: "2026-06-15 09:15",
    jobId: "job-402",
    paymentMethod: "Banka Havalesi",
  },
  {
    id: "txn-1003",
    userId: "usr-203",
    userName: "Mehmet Demir",
    amount: 2300.0,
    commission: 230.0,
    status: "pending",
    date: "2026-06-14 18:45",
    jobId: "job-403",
    paymentMethod: "Kredi Karti",
  },
  {
    id: "txn-1004",
    userId: "usr-204",
    userName: "Ayse Celik",
    amount: 450.0,
    commission: 45.0,
    status: "failed",
    date: "2026-06-14 16:20",
    jobId: "job-404",
    paymentMethod: "Kredi Karti",
  },
  {
    id: "txn-1005",
    userId: "usr-205",
    userName: "Burak Ozturk",
    amount: 3200.0,
    commission: 320.0,
    status: "refunded",
    date: "2026-06-14 14:00",
    jobId: "job-405",
    paymentMethod: "Banka Havalesi",
  },
  {
    id: "txn-1006",
    userId: "usr-206",
    userName: "Selin Yildiz",
    amount: 1750.0,
    commission: 175.0,
    status: "successful",
    date: "2026-06-14 11:30",
    jobId: "job-406",
    paymentMethod: "Kredi Karti",
  },
  {
    id: "txn-1007",
    userId: "usr-207",
    userName: "Can Aydin",
    amount: 980.0,
    commission: 98.0,
    status: "successful",
    date: "2026-06-13 15:45",
    jobId: "job-407",
    paymentMethod: "Kredi Karti",
  },
  {
    id: "txn-1008",
    userId: "usr-208",
    userName: "Deniz Kara",
    amount: 4100.0,
    commission: 410.0,
    status: "pending",
    date: "2026-06-13 13:20",
    jobId: "job-408",
    paymentMethod: "Banka Havalesi",
  },
];

export function getTransactionStats() {
  const total = transactions.reduce((sum, t) => sum + t.amount, 0);
  const totalCommission = transactions.reduce((sum, t) => sum + t.commission, 0);
  const pending = transactions.filter((t) => t.status === "pending").length;
  const successful = transactions.filter((t) => t.status === "successful").length;
  return { total, totalCommission, pending, successful };
}

export type StatusTone = "approved" | "pending" | "danger" | "revision";

export function txnStatusTone(status: TransactionStatus): StatusTone {
  switch (status) {
    case "successful": return "approved";
    case "pending": return "pending";
    case "failed": return "danger";
    case "refunded": return "revision";
  }
}

export function txnStatusLabel(status: TransactionStatus): string {
  switch (status) {
    case "successful": return "Basarili";
    case "pending": return "Beklemede";
    case "failed": return "Basarisiz";
    case "refunded": return "Iade Edildi";
  }
}
