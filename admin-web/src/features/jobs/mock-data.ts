export type JobStatus = "pending" | "in_progress" | "completed" | "cancelled";

export type JobCategory = "Ev Temizligi" | "Klima Servisi" | "Boya Badana" | "Elektrik Tesisati" | "Su Tesisatcisi" | "Mobilya Montaj";

export type JobItem = {
  id: string;
  providerName: string;
  customerName: string;
  category: JobCategory;
  status: JobStatus;
  amount: number;
  date: string;
  city: string;
  address: string;
  description: string;
  timeline: JobTimelineEntry[];
};

export type JobTimelineEntry = {
  date: string;
  status: string;
  note: string;
};

export const jobs: JobItem[] = [
  {
    id: "job-401",
    providerName: "Ayse Nur Korkmaz",
    customerName: "Ahmet Yilmaz",
    category: "Ev Temizligi",
    status: "in_progress",
    amount: 1250,
    date: "2026-06-15",
    city: "Istanbul / Kadikoy",
    address: "Bagdat Cad. No:42, Kadikoy",
    description: "3+1 daire genel temizlik, camlar dahil",
    timeline: [
      { date: "2026-06-15 10:30", status: "is_basladi", note: "Hizmet veren adrese ulasti" },
      { date: "2026-06-15 09:00", status: "onaylandi", note: "Is onaylandi ve basladi" },
      { date: "2026-06-14 18:00", status: "teklif_verildi", note: "Hizmet veren teklif verdi: 1.250 TL" },
      { date: "2026-06-14 15:00", status: "olusturuldu", note: "Musteri is talebi olusturdu" },
    ],
  },
  {
    id: "job-402",
    providerName: "Mustafa Eren Celik",
    customerName: "Zeynep Kaya",
    category: "Klima Servisi",
    status: "completed",
    amount: 850,
    date: "2026-06-14",
    city: "Ankara / Cankaya",
    address: "Tunali Hilmi Cad. No:15, Cankaya",
    description: "Klima bakim ve gaz dolumu",
    timeline: [
      { date: "2026-06-14 16:00", status: "tamamlandi", note: "Is basariyla tamamlandi" },
      { date: "2026-06-14 13:00", status: "is_basladi", note: "Hizmet veren adrese ulasti" },
      { date: "2026-06-13 12:00", status: "onaylandi", note: "Is onaylandi ve basladi" },
      { date: "2026-06-13 10:00", status: "teklif_verildi", note: "Hizmet veren teklif verdi: 850 TL" },
    ],
  },
  {
    id: "job-403",
    providerName: "Elif Demir",
    customerName: "Mehmet Demir",
    category: "Boya Badana",
    status: "pending",
    amount: 2300,
    date: "2026-06-15",
    city: "Izmir / Karsiyaka",
    address: "Mustafa Kemal Cad. No:78, Karsiyaka",
    description: "2+1 daire tum odalar boya badana",
    timeline: [
      { date: "2026-06-14 18:45", status: "olusturuldu", note: "Musteri is talebi olusturdu" },
    ],
  },
  {
    id: "job-404",
    providerName: "Can Aydin",
    customerName: "Ayse Celik",
    category: "Elektrik Tesisati",
    status: "cancelled",
    amount: 450,
    date: "2026-06-13",
    city: "Bursa / Nilufer",
    address: "Fatih Cad. No:23, Nilufer",
    description: "Priz ve anahtar degisimi",
    timeline: [
      { date: "2026-06-14 16:20", status: "iptal_edildi", note: "Musteri tarafindan iptal edildi" },
      { date: "2026-06-13 15:00", status: "olusturuldu", note: "Musteri is talebi olusturdu" },
    ],
  },
  {
    id: "job-405",
    providerName: "Ayse Nur Korkmaz",
    customerName: "Burak Ozturk",
    category: "Ev Temizligi",
    status: "completed",
    amount: 3200,
    date: "2026-06-12",
    city: "Istanbul / Besiktas",
    address: "Barbaros Bulvari No:56, Besiktas",
    description: "4+1 daire detayli temizlik paketi",
    timeline: [
      { date: "2026-06-12 18:00", status: "tamamlandi", note: "Is basariyla tamamlandi" },
      { date: "2026-06-12 10:00", status: "is_basladi", note: "Hizmet veren adrese ulasti" },
      { date: "2026-06-11 16:00", status: "onaylandi", note: "Is onaylandi ve basladi" },
    ],
  },
  {
    id: "job-406",
    providerName: "Mustafa Eren Celik",
    customerName: "Selin Yildiz",
    category: "Klima Servisi",
    status: "in_progress",
    amount: 1750,
    date: "2026-06-15",
    city: "Ankara / Kecioren",
    address: "Gazino Cad. No:12, Kecioren",
    description: "Klima montaji ve elektrik baglantisi",
    timeline: [
      { date: "2026-06-15 09:30", status: "is_basladi", note: "Hizmet veren adrese ulasti" },
      { date: "2026-06-14 20:00", status: "onaylandi", note: "Is onaylandi ve basladi" },
    ],
  },
  {
    id: "job-407",
    providerName: "Deniz Kara",
    customerName: "Can Aydin",
    category: "Su Tesisatcisi",
    status: "completed",
    amount: 980,
    date: "2026-06-13",
    city: "Istanbul / Uskudar",
    address: "Baglarbasi Cad. No:34, Uskudar",
    description: "Mutfak bataryasi degisimi ve kacak tamiri",
    timeline: [
      { date: "2026-06-13 17:00", status: "tamamlandi", note: "Is basariyla tamamlandi" },
      { date: "2026-06-13 14:00", status: "is_basladi", note: "Hizmet veren adrese ulasti" },
    ],
  },
  {
    id: "job-408",
    providerName: "Burak Ozturk",
    customerName: "Deniz Kara",
    category: "Mobilya Montaj",
    status: "pending",
    amount: 4100,
    date: "2026-06-15",
    city: "Istanbul / Atasehir",
    address: "Kucukbakkalkoy Mah. No:8, Atasehir",
    description: "Tam takim mutfak dolabi montaji",
    timeline: [
      { date: "2026-06-13 13:20", status: "olusturuldu", note: "Musteri is talebi olusturdu" },
    ],
  },
];

export function getJobStats() {
  const total = jobs.length;
  const inProgress = jobs.filter((j) => j.status === "in_progress").length;
  const completed = jobs.filter((j) => j.status === "completed").length;
  const pending = jobs.filter((j) => j.status === "pending").length;
  const totalRevenue = jobs.reduce((sum, j) => sum + j.amount, 0);
  return { total, inProgress, completed, pending, totalRevenue };
}

export type StatusTone = "approved" | "pending" | "danger" | "revision";

export function jobStatusTone(status: JobStatus): StatusTone {
  switch (status) {
    case "completed": return "approved";
    case "in_progress": return "revision";
    case "cancelled": return "danger";
    default: return "pending";
  }
}

export function jobStatusLabel(status: JobStatus): string {
  switch (status) {
    case "pending": return "Beklemede";
    case "in_progress": return "Devam Ediyor";
    case "completed": return "Tamamlandi";
    case "cancelled": return "Iptal";
    default: return "Beklemede";
  }
}
