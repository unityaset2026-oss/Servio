import { getReviews, getReviewStats, type ReviewTargetFilter } from "@/lib/data/reviews";
import { ReviewModerationTable } from "./review-moderation-table";

type Props = {
  searchParams: Promise<{ page?: string; filter?: string }>;
};

function normalizeFilter(value?: string): ReviewTargetFilter {
  if (value === "provider" || value === "customer" || value === "hidden") {
    return value;
  }
  return "all";
}

export default async function ReviewsPage({ searchParams }: Props) {
  const params = await searchParams;
  const page = Number(params.page) || 1;
  const filter = normalizeFilter(params.filter);
  const [{ data: reviews, total }, stats] = await Promise.all([
    getReviews(page, filter),
    getReviewStats(),
  ]);

  return (
    <ReviewModerationTable
      reviews={reviews}
      total={total}
      page={page}
      activeFilter={filter}
      stats={stats}
    />
  );
}
