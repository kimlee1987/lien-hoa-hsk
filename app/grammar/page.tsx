"use client";
import {useEffect,useMemo,useState} from "react";
import Sidebar from "@/components/Sidebar";
import {createClient} from "@/lib/supabase/client";
type Example={zh:string;pinyin:string;vi:string};
type Grammar={id:string;title:string;level:number;pattern:string;meaning:string;examples:Example[]};
type GrammarRow={id:string;title:string;hsk_level:number;pattern:string|null;explanation_vi:string|null;examples:unknown};
export default function GrammarPage(){
 const [points,setPoints]=useState<Grammar[]>([]);const [level,setLevel]=useState("all");
 const [loading,setLoading]=useState(true);const [error,setError]=useState("");
 useEffect(()=>{let active=true;async function load(){try{
  const sb=createClient();
  const {data,error}=await sb.from("grammar_points").select("id,hsk_level,title,pattern,explanation_vi,examples").eq("is_published",true).order("hsk_level").limit(300);
  if(error)throw error;
  const rows=(data||[]) as GrammarRow[];
  const mapped=rows.map(row=>({id:row.id,title:row.title,level:row.hsk_level,pattern:row.pattern||"",meaning:row.explanation_vi||"",examples:(Array.isArray(row.examples)?row.examples:[]).map((item)=>{const e=(item&&typeof item==="object"?item:{}) as Record<string,unknown>;return {zh:typeof e.zh==="string"?e.zh:"",pinyin:typeof e.pinyin==="string"?e.pinyin:"",vi:typeof e.vi==="string"?e.vi:""};})}));
  if(active)setPoints(mapped);
 }catch(e){if(active)setError(e instanceof Error?e.message:"Không tải được dữ liệu ngữ pháp");}
 finally{if(active)setLoading(false);}}
 void load();return()=>{active=false};
 },[]);
 const shown=useMemo(()=>points.filter(p=>level==="all"||p.level===Number(level)),[points,level]);
 return <div className="min-h-screen bg-slate-50 md:flex"><Sidebar/><main id="main-content" className="flex-1 min-w-0 max-w-7xl mx-auto p-4 sm:p-6 lg:p-9">
  <header className="mb-6"><p className="text-emerald-700 text-xs tracking-[.2em] font-bold">GRAMMAR CENTER · SUPABASE</p><h1 className="text-3xl sm:text-4xl tracking-tight font-bold text-slate-900 mt-2">Ngữ pháp tiếng Trung</h1><p className="text-slate-500 mt-2">Mẫu cấu trúc, giải thích tiếng Việt, pinyin và ví dụ đã được xuất bản.</p></header>
  <div className="flex flex-wrap items-center gap-3 mt-5"><label htmlFor="grammar-level" className="text-sm font-medium text-slate-700">Lọc cấp độ</label><select id="grammar-level" value={level} onChange={e=>setLevel(e.target.value)} className="border rounded-xl p-3 bg-white"><option value="all">Tất cả cấp độ</option>{Array.from({length:9},(_,i)=><option key={i+1} value={String(i+1)}>HSK {i+1}</option>)}</select><span className="text-xs text-slate-500">{loading?"Đang tải…":error?"Không có dữ liệu":shown.length+" mục đã xuất bản"}</span></div>
  {loading?<div role="status" className="mt-6 rounded-2xl border bg-white p-6 text-slate-500">Đang tải dữ liệu ngữ pháp…</div>:error?<div role="alert" className="mt-6 rounded-2xl border border-amber-200 bg-amber-50 p-5 text-sm text-amber-900">Không thể tải kho ngữ pháp: {error}</div>:shown.length===0?<section className="mt-6 rounded-2xl border bg-white p-6 sm:p-8"><h2 className="font-semibold text-lg text-slate-900">Chưa có mẫu ngữ pháp được xuất bản</h2><p className="text-sm text-slate-500 mt-2 leading-6">Các mục ngữ pháp chỉ xuất hiện tại đây sau khi được biên soạn, rà soát và xuất bản trong CMS. Không hiển thị dữ liệu minh họa thay cho học liệu chính thức.</p></section>:<section className="grid md:grid-cols-2 gap-4 mt-5">{shown.map(p=><article key={p.id} className="rounded-2xl border bg-white p-5 shadow-sm"><span className="text-xs bg-emerald-50 text-emerald-700 rounded-full px-2 py-1">HSK {p.level}</span><h2 className="text-xl font-semibold mt-3">{p.title}</h2>{p.pattern&&<p className="font-mono bg-slate-50 rounded-lg p-3 mt-3">{p.pattern}</p>}{p.meaning&&<p className="text-slate-600 mt-3">{p.meaning}</p>}{p.examples.length>0&&<div className="border-t mt-4 pt-3 space-y-3">{p.examples.map((e,i)=><div key={i}>{e.zh&&<p className="text-lg font-medium">{e.zh}</p>}{e.pinyin&&<p className="text-sm text-emerald-700">{e.pinyin}</p>}{e.vi&&<p className="text-sm text-slate-500">{e.vi}</p>}</div>)}</div>}</article>)}</section>}
 </main></div>;
}