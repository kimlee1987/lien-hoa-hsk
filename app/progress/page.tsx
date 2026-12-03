"use client";
import {useEffect,useState} from "react";
import Link from "next/link";
import Sidebar from "@/components/Sidebar";
import {createClient} from "@/lib/supabase/client";
type Summary={completed:number;total:number;message:string};
export default function ProgressPage(){
 const [summary,setSummary]=useState<Summary>({completed:0,total:0,message:"Đang kiểm tra tiến độ tài khoản…"});
 const [loading,setLoading]=useState(true);const [error,setError]=useState("");const [signedIn,setSignedIn]=useState(false);
 useEffect(()=>{let active=true;async function load(){try{
  const sb=createClient();const {data:{user},error:userError}=await sb.auth.getUser();if(userError)throw userError;
  if(!user){if(active){setSignedIn(false);setSummary({completed:0,total:0,message:"Đăng nhập để xem tiến độ bài học được đồng bộ."});}return;}
  const {data,error}=await sb.from("lesson_progress").select("status,score,updated_at").eq("user_id",user.id);
  if(error)throw error;const rows=data||[];
  if(active){setSignedIn(true);setSummary({completed:rows.filter(row=>row.status==="completed").length,total:rows.length,message:rows.length?"Dữ liệu tiến độ được đọc trực tiếp từ Supabase.":"Tài khoản chưa có bản ghi tiến độ bài học."});}
 }catch(e){if(active)setError(e instanceof Error?e.message:"Không truy vấn được tiến độ");}
 finally{if(active)setLoading(false);}}
 void load();return()=>{active=false};
 },[]);
 const percent=summary.total?Math.round(summary.completed/summary.total*100):0;
 return <div className="md:flex min-h-screen bg-slate-50"><Sidebar/><main id="main-content" className="flex-1 min-w-0 max-w-5xl mx-auto p-4 sm:p-6 lg:p-9">
  <header><p className="text-emerald-700 font-semibold text-xs tracking-[.2em]">LEARNING PROGRESS · SUPABASE</p><h1 className="text-3xl sm:text-4xl font-bold mt-2 text-slate-900">Tiến độ học tập</h1><p className="text-slate-500 mt-2">Theo dõi các bài học đã hoàn thành được đồng bộ trong tài khoản.</p></header>
  {loading?<div role="status" className="mt-6 rounded-2xl border bg-white p-6 text-slate-500">Đang tải tiến độ học tập…</div>:error?<div role="alert" className="mt-6 rounded-2xl border border-amber-200 bg-amber-50 p-5 text-amber-900">Không thể tải tiến độ: {error}</div>:!signedIn?<section className="mt-6 rounded-2xl border bg-white p-6 sm:p-8"><h2 className="text-lg font-semibold text-slate-900">Đăng nhập để đồng bộ tiến độ</h2><p className="text-sm text-slate-500 mt-2">Tiến độ học tập cá nhân chỉ được hiển thị sau khi xác thực tài khoản.</p><Link href="/account" className="inline-flex mt-5 rounded-xl bg-emerald-700 text-white px-4 py-3 text-sm font-semibold">Đăng nhập / Đăng ký</Link></section>:<><section className="grid sm:grid-cols-2 gap-4 mt-6"><article className="bg-white border rounded-2xl p-5"><p className="text-sm text-slate-500">Bài học hoàn thành</p><p className="text-3xl font-bold mt-2 tabular-nums">{summary.completed}/{summary.total}</p><div className="h-3 bg-slate-100 rounded-full mt-3 overflow-hidden"><div className="h-full bg-emerald-600 transition-all" style={{width:percent+"%"}}/></div><p className="text-sm text-slate-500 mt-2">{percent}% trên tổng số bản ghi tiến độ</p></article><article className="bg-white border rounded-2xl p-5"><p className="text-sm text-slate-500">Trạng thái đồng bộ</p><p className="font-semibold mt-3 text-slate-900">Supabase</p><p role="status" className="text-sm text-slate-500 mt-2">{summary.message}</p></article></section><p className="text-xs text-slate-500 mt-5">Số liệu phản ánh các bản ghi lesson_progress mà tài khoản hiện tại được phép đọc; không ước tính hoạt động chưa được lưu.</p></>}
 </main></div>;
}