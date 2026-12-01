"use client";
import { useCallback, useEffect, useMemo, useState } from "react";
import AdminCMSSidebar from "@/components/AdminCMSSidebar";
import AdminGuard from "@/components/AdminGuard";
import { createClient } from "@/lib/supabase/client";
import { Search, RefreshCw, Database, AlertCircle, CheckCircle2, ChevronLeft, ChevronRight } from "lucide-react";

type VocabularyDraft = {
  id: string; hanzi: string; hanviet: string | null; pinyin: string | null;
  meaning_vi: string | null; hsk_level: number | null; source_tag: string | null;
  source_stt: string | null; source_note_id: number | null; audio_filename: string | null;
  is_published: boolean;
};
const PAGE_SIZE = 100;

export default function VocabularyImportReviewPage() {
  const [rows, setRows] = useState<VocabularyDraft[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [level, setLevel] = useState("all");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(0);

  const load = useCallback(async () => {
    setLoading(true); setError("");
    try {
      const sb = createClient();
      let query = sb.from("vocabulary")
        .select("id,hanzi,hanviet,pinyin,meaning_vi,hsk_level,source_tag,source_stt,source_note_id,audio_filename,is_published", { count: "exact" })
        .eq("is_published", false)
        .order("hsk_level", { ascending: true })
        .order("hanzi", { ascending: true });
      if (level !== "all") query = query.eq("hsk_level", Number(level));
      const offset = page * PAGE_SIZE;
      const { data, count, error: queryError } = await query.range(offset, offset + PAGE_SIZE - 1);
      if (queryError) throw queryError;
      setRows((data || []) as VocabularyDraft[]);
      setTotal(count || 0);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Không tải được kho từ nháp.");
    } finally { setLoading(false); }
  }, [level, page]);

  useEffect(() => { void load(); }, [load]);

  const filtered = useMemo(() => {
    const needle = search.trim().toLowerCase();
    if (!needle) return rows;
    return rows.filter(row => [row.hanzi, row.hanviet || "", row.pinyin || "", row.meaning_vi || "", row.source_tag || ""]
      .some(value => value.toLowerCase().includes(needle)));
  }, [rows, search]);

  const incomplete = rows.filter(row => !row.hanzi?.trim() || !row.pinyin?.trim() || !row.meaning_vi?.trim()).length;
  const pageCount = Math.max(1, Math.ceil(total / PAGE_SIZE));
  const from = total ? page * PAGE_SIZE + 1 : 0;
  const to = Math.min((page + 1) * PAGE_SIZE, total);

  return <div className="min-h-screen bg-slate-50 md:flex"><AdminCMSSidebar/><main className="flex-1 min-w-0 max-w-7xl mx-auto p-4 sm:p-6 lg:p-8"><AdminGuard>
    <header className="flex flex-wrap items-start justify-between gap-4"><div><p className="text-xs font-bold tracking-[.2em] text-emerald-700">CONTENT REVIEW · VOCABULARY IMPORT</p><h1 className="text-3xl font-bold tracking-tight text-slate-900 mt-2">Rà soát kho từ vựng nhập</h1><p className="text-slate-600 mt-2">Dữ liệu nhập được giữ ở trạng thái nháp. Trang này chỉ rà soát, không xuất bản.</p></div><button onClick={() => void load()} disabled={loading} className="inline-flex items-center gap-2 rounded-xl border bg-white px-4 py-2.5 text-sm font-medium disabled:opacity-50"><RefreshCw size={16} className={loading ? "animate-spin" : ""}/> Làm mới</button></header>
    <section className="grid sm:grid-cols-3 gap-3 mt-6"><div className="rounded-2xl border bg-white p-4"><Database className="text-emerald-700" size={20}/><p className="text-sm text-slate-500 mt-2">Tổng nháp theo bộ lọc</p><p className="text-2xl font-bold mt-1">{total.toLocaleString("vi-VN")}</p></div><div className="rounded-2xl border bg-white p-4"><CheckCircle2 className="text-emerald-700" size={20}/><p className="text-sm text-slate-500 mt-2">Bản ghi trang hiện tại</p><p className="text-2xl font-bold mt-1">{rows.length.toLocaleString("vi-VN")}</p></div><div className="rounded-2xl border bg-white p-4"><AlertCircle className="text-amber-700" size={20}/><p className="text-sm text-slate-500 mt-2">Thiếu Hán tự / Pinyin / nghĩa (trang)</p><p className="text-2xl font-bold mt-1">{incomplete.toLocaleString("vi-VN")}</p></div></section>
    <div className="rounded-xl border border-blue-200 bg-blue-50 p-3 text-sm text-blue-900 mt-5">Tải 100 bản ghi mỗi trang. Tìm kiếm áp dụng trên trang đang tải. Không có nút xuất bản hàng loạt.</div>{error&&<div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 text-rose-800 p-4 mt-4">{error}</div>}
    <div className="flex flex-col sm:flex-row gap-3 mt-5"><div className="relative flex-1"><Search className="absolute left-3 top-3.5 text-slate-400" size={17}/><input value={search} onChange={e=>setSearch(e.target.value)} placeholder="Tìm trong trang: Hán tự, Hán Việt, pinyin, nghĩa..." className="w-full rounded-xl border bg-white py-3 pl-10 pr-3"/></div><select value={level} onChange={e=>{setLevel(e.target.value);setPage(0);setSearch("");}} className="rounded-xl border bg-white px-4 py-3"><option value="all">Tất cả HSK</option>{Array.from({length:9},(_,i)=><option key={i+1} value={String(i+1)}>HSK {i+1}</option>)}</select></div>
    <p className="text-sm text-slate-500 mt-4">{loading?"Đang tải dữ liệu...":`Hiển thị ${from.toLocaleString("vi-VN")}–${to.toLocaleString("vi-VN")} / ${total.toLocaleString("vi-VN")} bản ghi · ${filtered.length.toLocaleString("vi-VN")} phù hợp tìm kiếm trang`}</p>
    <div className="overflow-x-auto rounded-2xl border bg-white mt-3"><table className="w-full min-w-[900px] text-sm"><thead className="bg-slate-100 text-slate-600"><tr><th className="p-3 text-left">Hán tự</th><th className="p-3 text-left">Hán Việt</th><th className="p-3 text-left">Pinyin</th><th className="p-3 text-left">Nghĩa tiếng Việt</th><th className="p-3 text-left">Cấp</th><th className="p-3 text-left">Nguồn</th><th className="p-3 text-left">Trạng thái</th></tr></thead><tbody>{filtered.map(row=><tr key={row.id} className="border-t align-top hover:bg-slate-50"><td className="p-3 text-xl font-semibold">{row.hanzi||"—"}</td><td className="p-3">{row.hanviet||"—"}</td><td className="p-3 text-emerald-700">{row.pinyin||"—"}</td><td className="p-3 max-w-sm">{row.meaning_vi||"—"}</td><td className="p-3">{row.hsk_level?"HSK "+row.hsk_level:"Chưa phân cấp"}</td><td className="p-3 text-xs">{row.source_tag||"—"}{row.source_stt&&<span className="block text-slate-400">#{row.source_stt}</span>}</td><td className="p-3"><span className="rounded-full bg-amber-50 text-amber-800 px-2 py-1 text-xs">Nháp</span></td></tr>)}</tbody></table>{!loading&&!filtered.length&&<div className="p-8 text-center text-slate-500">Không có kết quả phù hợp trong trang hiện tại.</div>}</div>
    <div className="flex flex-wrap items-center justify-between gap-3 mt-4"><p className="text-sm text-slate-500">Trang {page+1} / {pageCount}</p><div className="flex gap-2"><button onClick={()=>setPage(p=>Math.max(0,p-1))} disabled={loading||page===0} className="inline-flex items-center gap-2 rounded-xl border bg-white px-4 py-2 disabled:opacity-40"><ChevronLeft size={16}/> Trang trước</button><button onClick={()=>setPage(p=>Math.min(pageCount-1,p+1))} disabled={loading||page>=pageCount-1} className="inline-flex items-center gap-2 rounded-xl border bg-white px-4 py-2 disabled:opacity-40">Trang sau <ChevronRight size={16}/></button></div></div>
  </AdminGuard></main></div>;
}
