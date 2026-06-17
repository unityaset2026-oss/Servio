export type UserRole = "musteri" | "hizmet_veren" | "admin";

export type UserStatus = "active" | "suspended" | "pending";

export type UserItem = {
  id: string;
  fullName: string;
  email: string;
  role: UserRole;
  registeredAt: string;
  lastLogin: string;
  status: UserStatus;
  phone: string;
  city: string;
  totalJobs: number;
  totalSpent: number;
};

export const users: UserItem[] = [
  {
    id: "usr-101",
    fullName: "Ahmet Yilmaz",
    email: "ahmet@example.com",
    role: "musteri",
    registeredAt: "2026-01-15",
    lastLogin: "2026-06-15 10:30",
    status: "active",
    phone: "+90 532 111 2233",
    city: "Istanbul",
    totalJobs: 12,
    totalSpent: 8750,
  },
  {
    id: "usr-102",
    fullName: "Ayse Nur Korkmaz",
    email: "ayse@example.com",
    role: "hizmet_veren",
    registeredAt: "2026-02-20",
    lastLogin: "2026-06-15 09:45",
    status: "active",
    phone: "+90 533 222 3344",
    city: "Istanbul / Kadikoy",
    totalJobs: 24,
    totalSpent: 0,
  },
  {
    id: "usr-103",
    fullName: "Mustafa Eren Celik",
    email: "mustafa@example.com",
    role: "hizmet_veren",
    registeredAt: "2026-03-10",
    lastLogin: "2026-06-14 18:20",
    status: "active",
    phone: "+90 534 333 4455",
    city: "Ankara / Cankaya",
    totalJobs: 18,
    totalSpent: 0,
  },
  {
    id: "usr-104",
    fullName: "Zeynep Kaya",
    email: "zeynep@example.com",
    role: "musteri",
    registeredAt: "2026-04-05",
    lastLogin: "2026-06-13 22:10",
    status: "active",
    phone: "+90 535 444 5566",
    city: "Izmir",
    totalJobs: 5,
    totalSpent: 3200,
  },
  {
    id: "usr-105",
    fullName: "Elif Demir",
    email: "elif@example.com",
    role: "hizmet_veren",
    registeredAt: "2026-04-18",
    lastLogin: "2026-06-10 14:30",
    status: "suspended",
    phone: "+90 536 555 6677",
    city: "Izmir / Karsiyaka",
    totalJobs: 3,
    totalSpent: 0,
  },
  {
    id: "usr-106",
    fullName: "Mehmet Demir",
    email: "mehmet@example.com",
    role: "musteri",
    registeredAt: "2026-05-01",
    lastLogin: "2026-06-15 08:00",
    status: "active",
    phone: "+90 537 666 7788",
    city: "Ankara",
    totalJobs: 8,
    totalSpent: 5600,
  },
  {
    id: "usr-107",
    fullName: "Burak Ozturk",
    email: "burak@example.com",
    role: "hizmet_veren",
    registeredAt: "2026-05-15",
    lastLogin: "2026-06-12 16:45",
    status: "pending",
    phone: "+90 538 777 8899",
    city: "Bursa",
    totalJobs: 0,
    totalSpent: 0,
  },
  {
    id: "usr-108",
    fullName: "Selin Yildiz",
    email: "selin@example.com",
    role: "admin",
    registeredAt: "2026-01-01",
    lastLogin: "2026-06-15 11:00",
    status: "active",
    phone: "+90 539 888 9900",
    city: "Istanbul",
    totalJobs: 0,
    totalSpent: 0,
  },
];

export function getUserStats() {
  const total = users.length;
  const active = users.filter((u) => u.status === "active").length;
  const hizmetVeren = users.filter((u) => u.role === "hizmet_veren").length;
  const musteri = users.filter((u) => u.role === "musteri").length;
  return { total, active, hizmetVeren, musteri };
}

export type StatusTone = "approved" | "pending" | "danger" | "revision";

export function userStatusTone(status: UserStatus): StatusTone {
  switch (status) {
    case "active": return "approved";
    case "pending": return "pending";
    case "suspended": return "danger";
  }
}

export function userStatusLabel(status: UserStatus): string {
  switch (status) {
    case "active": return "Aktif";
    case "pending": return "Beklemede";
    case "suspended": return "Askida";
  }
}
