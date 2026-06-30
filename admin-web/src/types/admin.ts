export type AdminProfile = {
  id: string;
  full_name: string | null;
  email: string | null;
  role: string;
};

export type AdminAccessState =
  | { kind: "setup" }
  | { kind: "anonymous" }
  | { kind: "forbidden"; profile: AdminProfile | null }
  | { kind: "authorized"; profile: AdminProfile };

export type ActionResult =
  | { success: true; warning?: string }
  | { success: false; error: string };
