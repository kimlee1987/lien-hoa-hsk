"use client";
import { useEffect, useState } from "react";
import type { ReactNode } from "react";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";

export default function AdminGuard({ children }: { children: ReactNode }) {
  const [state, setState] = useState<"loading" | "denied" | "allowed">("loading");
  const [message, setMessage] = useState("");
  useEffect(() => {
    let active = true;
    async function check() {
      try {
        const supabase = createClient();
        const { data: { user } } = await supabase.auth.getUser();
        if (!user) {
          if (active) { setState("denied"); setMessage("Đăng nhập để kiểm tra quyền quản trị."); }
          return;
        }
        const { data, error } = await supabase.from("user_roles").select("role").eq("user_id", user.id);
        if (error) throw error;
        const allowed = (data || []).some(row => row.role === "admin" || row.role === "editor");
        if (active) { setState(allowed ? "allowed" : "denied"); setMessage(allowed ? "" : "Tài khoản chưa có quyền admin/editor."); }
      } catch (error) {
        if (active) { setState("denied"); setMessage(error instanceof Error ? error.message : "Không kiểm tra được quyền truy cập"); }
      }
    }
    void check();
    return () => { active = false; };
  }, []);
  if (state === "loading") return <div className="min-h-[40vh] grid place-items-center text-slate-500">Đang xác minh quyền...</div>;
  if (state === "denied") return (
    <section className="max-w-lg mx-auto border bg-white rounded-2xl p-6 mt-8">
      <h1 className="text-xl font-bold">Khu vực quản trị</h1>
      <p className="text-slate-600 mt-3">{message}</p>
      <Link href="/account" className="inline-block mt-5 rounded-xl bg-emerald-700 text-white px-4 py-3">Đăng nhập / tài khoản</Link>
      <Link href="/admin/setup" className="inline-block mt-5 border rounded-xl px-4 py-3">Hướng dẫn cấp Admin</Link>\n      <Link href="/" className="inline-block ml-2 mt-5 border rounded-xl px-4 py-3">Về Dashboard</Link>
    </section>
  );
  return <>{children}</>;
}
