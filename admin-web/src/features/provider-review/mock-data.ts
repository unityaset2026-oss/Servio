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

export const providerReviewQueue: ProviderReviewItem[] = [
  {
    id: "prov-101",
    fullName: "Ayse Nur Korkmaz",
    city: "Istanbul / Kadikoy",
    category: "Ev Temizligi",
    submittedAt: "2026-06-14 11:20",
    verificationStatus: "pending",
    completionRate: 88,
    missingDocuments: 1,
  },
  {
    id: "prov-102",
    fullName: "Mustafa Eren Celik",
    city: "Ankara / Cankaya",
    category: "Klima Servisi",
    submittedAt: "2026-06-14 09:05",
    verificationStatus: "pending",
    completionRate: 100,
    missingDocuments: 0,
  },
  {
    id: "prov-103",
    fullName: "Elif Demir",
    city: "Izmir / Karsiyaka",
    category: "Boya Badana",
    submittedAt: "2026-06-13 17:40",
    verificationStatus: "needs_revision",
    completionRate: 72,
    missingDocuments: 2,
  },
];
