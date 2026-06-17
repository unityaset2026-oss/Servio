"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { useRouter } from "next/navigation";
import { getSupabaseBrowserClient } from "@/lib/supabase/browser";
import {
  type LoginFormValues,
  loginSchema,
} from "@/lib/validations/login-schema";

type LoginFormProps = {
  isSupabaseConfigured: boolean;
  reason?: string;
};

export function LoginForm({ isSupabaseConfigured, reason }: LoginFormProps) {
  const router = useRouter();
  const [submitError, setSubmitError] = useState<string | null>(null);
  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormValues>({
    resolver: zodResolver(loginSchema),
    defaultValues: {
      email: "",
      password: "",
    },
  });

  async function onSubmit(values: LoginFormValues) {
    setSubmitError(null);

    const supabase = getSupabaseBrowserClient();

    if (!supabase) {
      setSubmitError("Supabase yapılandırması eksik.");
      return;
    }

    const { error } = await supabase.auth.signInWithPassword(values);

    if (error) {
      setSubmitError(error.message);
      return;
    }

    router.push("/admin");
    router.refresh();
  }

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-5">
      {reason === "forbidden" ? (
        <div className="rounded-2xl border border-[rgba(143,45,36,0.2)] bg-[rgba(143,45,36,0.08)] px-4 py-3 text-sm text-[var(--color-danger)]">
          Bu hesap admin yetkisine sahip değil.
        </div>
      ) : null}

      {!isSupabaseConfigured ? (
        <div className="rounded-2xl border border-[rgba(138,97,22,0.2)] bg-[rgba(138,97,22,0.08)] px-4 py-3 text-sm text-[var(--color-warning)]">
          Girişi test etmek için `.env.local` içinde Supabase bilgilerini tanımlayın.
        </div>
      ) : null}

      <label className="block space-y-2">
        <span className="text-sm font-medium text-[var(--color-copy)]">
          E-posta
        </span>
        <input
          {...register("email")}
          type="email"
          autoComplete="email"
          className="w-full rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] px-4 py-3 outline-none transition focus:border-[var(--color-brand)]"
          placeholder="admin@servio.app"
        />
        {errors.email ? (
          <span className="text-sm text-[var(--color-danger)]">
            {errors.email.message}
          </span>
        ) : null}
      </label>

      <label className="block space-y-2">
        <span className="text-sm font-medium text-[var(--color-copy)]">
          Şifre
        </span>
        <input
          {...register("password")}
          type="password"
          autoComplete="current-password"
          className="w-full rounded-2xl border border-[var(--color-line)] bg-[var(--color-panel-strong)] px-4 py-3 outline-none transition focus:border-[var(--color-brand)]"
          placeholder="********"
        />
        {errors.password ? (
          <span className="text-sm text-[var(--color-danger)]">
            {errors.password.message}
          </span>
        ) : null}
      </label>

      {submitError ? (
        <div className="rounded-2xl border border-[rgba(143,45,36,0.2)] bg-[rgba(143,45,36,0.08)] px-4 py-3 text-sm text-[var(--color-danger)]">
          {submitError}
        </div>
      ) : null}

      <button
        type="submit"
        disabled={!isSupabaseConfigured || isSubmitting}
        className="w-full rounded-full bg-[var(--color-brand)] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[var(--color-brand-strong)] disabled:cursor-not-allowed disabled:opacity-60"
      >
        {isSubmitting ? "Giriş yapılıyor..." : "Admin girişi"}
      </button>
    </form>
  );
}
