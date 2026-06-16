import { getUsers } from "@/lib/data/users";
import { UserTable } from "./user-table";

export default async function UsersPage() {
  const users = await getUsers();
  return <UserTable users={users} />;
}
