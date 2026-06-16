import { getCategories } from "@/lib/data/categories";
import { CategoryTable } from "./category-table";

type Props = { searchParams: Promise<{ page?: string }> };

export default async function CategoriesPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: categories, total } = await getCategories(page);
  return <CategoryTable categories={categories} total={total} page={page} />;
}
