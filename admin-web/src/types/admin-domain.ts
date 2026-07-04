export type StatusTone = "approved" | "pending" | "danger" | "revision";

export type ProviderReviewItem = {
  id: string;
  fullName: string;
  city: string;
  category: string;
  submittedAt: string;
  verificationStatus: "pending" | "approved" | "needs_revision" | "rejected";
  verificationNote?: string;
  completionRate: number;
  missingDocuments: number;
};

export type TransactionStatus =
  | "successful"
  | "pending"
  | "failed"
  | "refunded";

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

export type JobStatus = "pending" | "in_progress" | "completed" | "cancelled";

export type JobCategory =
  | "Ev Temizligi"
  | "Klima Servisi"
  | "Boya Badana"
  | "Elektrik Tesisati"
  | "Su Tesisatcisi"
  | "Mobilya Montaj";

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
