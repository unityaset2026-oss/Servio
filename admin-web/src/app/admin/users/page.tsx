import { getUsers } from "@/lib/data/users";
import { UserTable } from "./user-table";

type Props = {
  searchParams: Promise<{ page?: string }>;
};

export default async function UsersPage({ searchParams }: Props) {
  const page = Number((await searchParams).page) || 1;
  const { data: users, total } = await getUsers(page);

  return <UserTable users={users} total={total} page={page} />;
}
