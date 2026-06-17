export type RefundStatus = "pending" | "approved" | "rejected" | "processing";

export type RefundReason =
  | "hizmet_alnamadi"
  | "hizmet_eksik"
  | "fiyat_uyusmazligi"
  | "cift_odeme"
  | "diger";

export type RefundItem = {
  id: string;
  jobId: string;
  jobDescription: string;
  userName: string;
  userId: string;
  amount: number;
  reason: RefundReason;
  reasonDetail: string;
  status: RefundStatus;
  date: string;
  providerName: string;
};

export const refundReasonLabels: Record<RefundReason, string> = {
  hizmet_alnamadi: "Hizmet Alinamadi",
  hizmet_eksik: "Hizmet Eksik Verildi",
  fiyat_uyusmazligi: "Fiyat Uyusmazligi",
  cift_odeme: "Cift Odeme",
  diger: "Diger",
};

export const refunds: RefundItem[] = [
  {
    id: "ref-501",
    jobId: "job-404",
    jobDescription: "Priz ve anahtar degisimi",
    userName: "Ayse Celik",
    userId: "usr-204",
    amount: 450,
    reason: "hizmet_alnamadi",
    reasonDetail: "Hizmet veren adrese gelmedi ve iletisime gecmedi.",
    status: "pending",
    date: "2026-06-14 17:30",
    providerName: "Can Aydin",
  },
  {
    id: "ref-502",
    jobId: "job-402",
    jobDescription: "Klima bakim ve gaz dolumu",
    userName: "Zeynep Kaya",
    userId: "usr-202",
    amount: 850,
    reason: "hizmet_eksik",
    reasonDetail: "Klima bakimi yapildi ancak gaz dolumu eksik yapildi.",
    status: "processing",
    date: "2026-06-14 20:15",
    providerName: "Mustafa Eren Celik",
  },
  {
    id: "ref-503",
    jobId: "job-405",
    jobDescription: "4+1 daire detayli temizlik paketi",
    userName: "Burak Ozturk",
    userId: "usr-205",
    amount: 3200,
    reason: "fiyat_uyusmazligi",
    reasonDetail: "Anlasilan fiyattan daha yuksek ucret talep edildi.",
    status: "pending",
    date: "2026-06-13 14:45",
    providerName: "Ayse Nur Korkmaz",
  },
  {
    id: "ref-504",
    jobId: "job-401",
    jobDescription: "3+1 daire genel temizlik",
    userName: "Ahmet Yilmaz",
    userId: "usr-201",
    amount: 1250,
    reason: "cift_odeme",
    reasonDetail: "Odeme iki kez cekildi, banka dekontu mevcut.",
    status: "approved",
    date: "2026-06-15 09:20",
    providerName: "Ayse Nur Korkmaz",
  },
  {
    id: "ref-505",
    jobId: "job-407",
    jobDescription: "Mutfak bataryasi degisimi",
    userName: "Can Aydin",
    userId: "usr-207",
    amount: 980,
    reason: "diger",
    reasonDetail: "Yanlis hizmet verildi, batarya yerine musluk takildi.",
    status: "rejected",
    date: "2026-06-13 16:00",
    providerName: "Deniz Kara",
  },
  {
    id: "ref-506",
    jobId: "job-403",
    jobDescription: "2+1 daire boya badana",
    userName: "Mehmet Demir",
    userId: "usr-203",
    amount: 2300,
    reason: "hizmet_alnamadi",
    reasonDetail: "Hizmet veren surekli erteleme yapti, 3 gun gecikti.",
    status: "pending",
    date: "2026-06-15 11:10",
    providerName: "Elif Demir",
  },
];

export function getRefundStats() {
  const total = refunds.length;
  const pending = refunds.filter((r) => r.status === "pending").length;
  const totalAmount = refunds.reduce((sum, r) => sum + r.amount, 0);
  const approvedAmount = refunds
    .filter((r) => r.status === "approved")
    .reduce((sum, r) => sum + r.amount, 0);
  return { total, pending, totalAmount, approvedAmount };
}

export type StatusTone = "approved" | "pending" | "danger" | "revision";

export function refundStatusTone(status: RefundStatus): StatusTone {
  switch (status) {
    case "approved": return "approved";
    case "processing": return "revision";
    case "pending": return "pending";
    case "rejected": return "danger";
  }
}

export function refundStatusLabel(status: RefundStatus): string {
  switch (status) {
    case "approved": return "Onaylandi";
    case "processing": return "Isleniyor";
    case "pending": return "Beklemede";
    case "rejected": return "Reddedildi";
  }
}
