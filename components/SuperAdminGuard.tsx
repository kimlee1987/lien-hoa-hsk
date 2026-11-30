"use client";
import {useEffect,useState} from "react";
import type {ReactNode} from "react";
import Link from "next/link";
import {createClient} from "@/lib/supabase/client";
export default function SuperAdminGuard({children}:{children:ReactNode}){
 const [status,setStatus]=useState<"loading"|"denied"|"allowed">("loading");
 const [detail,setDetail]=useState("");
 useEffect(()=>{let active=true;async function verify(){try{const sb=createClient();const {data:{user},error:userError}=await sb.auth.getUser();if(userError)throw userError;if(!user){if(active){setStatus("denied");setDetail("Vui lòng đăng nhập trước.");}return;}const {data,error}=await sb.from("user_roles").select("role").eq("user_id",user.id);if(error)throw error;const ok=(data||[]).some(r=>r.role==="superadmin");if(active){setStatus(ok?"allowed":"denied");setDetail(ok?"":"Tài khoản không có vai trò Super Admin.");}}catch(e){if(active){setStatus("denied");setDetail(e instanceof Error?e.message:"Không xác minh được quyền.");}}}void verify();return()=>{active=false}},[]);
 if(status==="loading")return <div className="min-h-[40vh] grid place-items-center text-slate-500">Đang xác minh quyền Super Admin…</div>;
 if(status==="denied")return <main className="min-h-screen bg-slate-50 p-6 grid place-items-center"><section className="max-w-lg bg-white border rounded-2xl p-6"><h1 className="text-xl font-bold">Super Admin Portal</h1><p className="mt-3 text-slate-600">{detail}</p><p className="mt-2 text-sm text-slate-500">Khu vực này chỉ dành cho tài khoản được cấp vai trò superadmin tại Supabase.</p><div className="flex flex-wrap gap-2 mt-5"><Link href="/account" className="rounded-xl bg-emerald-700 text-white px-4 py-3">Đăng nhập</Link><Link href="/admin/setup" className="rounded-xl border px-4 py-3">Thiết lập Super Admin</Link><Link href="/" className="rounded-xl border px-4 py-3">Learner Portal</Link></div></section></main>;
 return <>{children}</>;
}
