"use client";
import {useEffect,useState} from "react";
import Link from "next/link";
import Sidebar from "@/components/Sidebar";
import {createClient} from "@/lib/supabase/client";
import {GraduationCap,ArrowRight,Layers3} from "lucide-react";
type Level={id:string;level:number;title:string;description:string|null;is_published:boolean};
type Unit={id:string;hsk_level_id:string;title:string;description:string|null;is_published:boolean;sort_order:number};
export default function Roadmap(){
 const [levels,setLevels]=useState<Level[]>([]);const [units,setUnits]=useState<Unit[]>([]);
 const [loading,setLoading]=useState(true);const [error,setError]=useState("");
 useEffect(()=>{let active=true;async function load(){try{
  const sb=createClient();
  const [a,b]=await Promise.all([
   sb.from("hsk_levels").select("id,level,title,description,is_published").eq("is_published",true).order("level"),
   sb.from("units").select("id,hsk_level_id,title,description,is_published,sort_order").eq("is_published",true).order("sort_order")
  ]);
  if(a.error)throw a.error;if(b.error)throw b.error;
  if(active){setLevels(a.data||[]);setUnits(b.data||[]);}
 }catch(e){if(active)setError(e instanceof Error?e.message:"Không tải được lộ trình");}
 finally{if(active)setLoading(false);}}
 void load();return()=>{active=false};
 },[]);
 return <div className="min-h-screen bg-slate-50 md:flex"><Sidebar/><main id="main-content" className="flex-1 min-w-0 max-w-7xl mx-auto p-4 sm:p-6 lg:p-9">
  <header className="mb-6"><p className="text-emerald-700 text-xs tracking-[.2em] font-bold">LEARNING PATH · HSK 1–9</p><h1 className="text-3xl sm:text-4xl font-bold text-slate-900 mt-2">Lộ trình HSK</h1><p className="text-slate-500 mt-2">Chọn cấp độ đã được xuất bản để xem unit và học liệu chính thức.</p></header>
  <section className="rounded-3xl bg-gradient-to-br from-emerald-950 via-emerald-900 to-teal-800 p-6 sm:p-8 text-white mb-6"><div className="flex flex-wrap justify-between items-center gap-5"><div className="max-w-xl"><span className="text-xs tracking-[.2em] text-emerald-200 font-semibold">YOUR CHINESE JOURNEY</span><h2 className="text-2xl sm:text-3xl font-bold mt-3">Lộ trình theo dữ liệu đã duyệt</h2><p className="text-emerald-50/80 mt-3">Chỉ cấp độ và unit đã xuất bản mới xuất hiện trong khu vực học viên. Nội dung đang biên soạn được quản lý riêng trong CMS.</p></div><div className="rounded-2xl bg-white/10 border border-white/10 p-5 text-center"><GraduationCap size={26} className="mx-auto text-emerald-200"/><p className="text-3xl font-bold mt-2">{loading?"…":levels.length}</p><p className="text-xs text-emerald-100 mt-1">Cấp độ đã xuất bản</p></div></div></section>
  {loading?<div className="bg-white border rounded-2xl p-6 text-slate-500" role="status">Đang tải lộ trình…</div>:error?<div role="alert" className="rounded-xl bg-amber-50 p-4 text-amber-800">Không thể tải lộ trình: {error}</div>:levels.length===0?<section className="rounded-2xl border bg-white p-6 sm:p-8"><h2 className="font-semibold text-lg text-slate-900">Chưa có cấp độ được xuất bản</h2><p className="text-sm text-slate-500 mt-2 leading-6">Nội dung HSK sẽ xuất hiện tại đây sau khi được rà soát, phê duyệt và xuất bản trong CMS. Hiện tại chưa có dữ liệu cấp độ công khai để hiển thị.</p><Link href="/vocabulary" className="inline-flex items-center gap-2 mt-5 rounded-xl border px-4 py-2.5 text-sm font-medium">Mở kho từ vựng <ArrowRight size={15}/></Link></section>:<section className="grid sm:grid-cols-2 xl:grid-cols-3 gap-4">{levels.map(l=>{const levelUnits=units.filter(u=>u.hsk_level_id===l.id);return <article key={l.id} className="bg-white border rounded-2xl p-5 hover:border-emerald-200 transition"><div className="flex justify-between items-start gap-2"><div className="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-800 grid place-items-center font-bold text-lg">{l.level}</div><span className="text-xs bg-emerald-50 text-emerald-700 rounded-full px-2.5 py-1">Đã xuất bản</span></div><h2 className="font-semibold text-lg text-slate-900 mt-4">{l.title}</h2><p className="text-sm text-slate-500 mt-2 leading-6">{l.description||"Chương trình học đã được xuất bản."}</p><div className="flex items-center gap-2 text-xs text-slate-400 mt-4"><Layers3 size={14}/>{levelUnits.length} unit đã xuất bản</div>{levelUnits.length>0&&<div className="border-t mt-4 pt-3 space-y-2">{levelUnits.map(u=><div key={u.id} className="text-sm text-slate-700">{u.title}</div>)}</div>}<div className="flex flex-wrap gap-2 mt-5"><Link href={"/vocabulary?hsk="+l.level} className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-700 text-white px-3 py-2 text-sm font-semibold">Từ vựng <ArrowRight size={14}/></Link><Link href="/skills" className="rounded-xl border px-3 py-2 text-sm">4 kỹ năng</Link></div></article>})}</section>}
 </main></div>;
}