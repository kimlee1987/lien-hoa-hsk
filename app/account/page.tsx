"use client";

import { useState } from "react";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";

export default function Account() {
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState("");
  const [sending, setSending] = useState(false);

  async function signIn() {
    const normalizedEmail = email.trim();
    if (!normalizedEmail) {
      setStatus("Vui lòng nhập email.");
      return;
    }

    setSending(true);
    setStatus("");
    try {
      const supabase = createClient();
      const { error } = await supabase.auth.signInWithOtp({
        email: normalizedEmail,
        options: {
          emailRedirectTo: `${window.location.origin}/auth/callback`,
        },
      });
      if (error) throw error;
      setStatus("Đã gửi liên kết đăng nhập. Hãy kiểm tra hộp thư và thư rác.");
    } catch (error) {
      setStatus(
        error instanceof Error
          ? error.message
          : "Không gửi được liên kết đăng nhập.",
      );
    } finally {
      setSending(false);
    }
  }

  return (
    <main className="min-h-screen flex items-center justify-center p-6">
      <section className="max-w-md w-full bg-white border rounded-2xl p-6 shadow-sm">
        <p className="text-blue-700 font-semibold">LIÊN HOA HSK</p>
        <h1 className="text-2xl font-bold mt-2">Đăng nhập / Tạo tài khoản</h1>
        <p className="text-slate-500 my-3">
          Dùng email để nhận liên kết đăng nhập an toàn, không cần mật khẩu.
        </p>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            void signIn();
          }}
        >
          <label htmlFor="email" className="block text-sm font-medium mb-1">
            Email
          </label>
          <input
            id="email"
            className="border rounded-lg p-3 w-full"
            type="email"
            autoComplete="email"
            required
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            placeholder="Email của bạn"
          />
          <button
            type="submit"
            disabled={sending}
            className="mt-3 bg-blue-700 disabled:opacity-60 text-white rounded-lg p-3 w-full"
          >
            {sending ? "Đang gửi…" : "Gửi liên kết đăng nhập"}
          </button>
        </form>
        {status && (
          <p role="status" aria-live="polite" className="mt-3 text-sm">
            {status}
          </p>
        )}
        <Link href="/" className="block text-center text-sm text-blue-700 mt-5">
          ← Quay lại trang chủ
        </Link>
      </section>
    </main>
  );
}
