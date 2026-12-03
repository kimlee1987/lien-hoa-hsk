"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import AdminCMSSidebar from "@/components/AdminCMSSidebar";
import AdminGuard from "@/components/AdminGuard";
import { createClient } from "@/lib/supabase/client";

type WorkflowStatus = "draft" | "review" | "approved" | "published";
type Vocab = { id:string; hanzi:string; pinyin:string; meaning_vi:string; hsk_level:number; word_type:string|null; example_zh:string|null; example_pinyin:string|null; example_vi:string|null; is_published:boolean; workflow_status:WorkflowStatus; workflow_review_notes:string|null; review_status:"draft"|"needs_review"|"approved"|"rejected"; source_verified:boolean; review_notes:string|null };
type Grammar = { id:string; hsk_level:number; title:string; pattern:string|null; explanation_vi:string; examples:unknown[]; is_published:boolean; workflow_status:WorkflowStatus; workflow_review_notes:string|null };
const statusLabel:Record<WorkflowStatus,string>={draft:"Draft",review:"Chờ duyệt",approved:"Đã duyệt",published:"Published"};
const qualityLabel:Record<Vocab["review_status"],string>={draft:"Chưa kiểm duyệt",needs_review:"Chờ kiểm tra chất lượng",approved:"Đạt kiểm duyệt",rejected:"Không đạt"};

export default function ContentCMS(){
  const [tab,setTab]=useState<"vocab"|"grammar">("vocab");
  const [words,setWords]=useState<Vocab[]>([]);
  const [grammar,setGrammar]=useState<Grammar[]>([]);
  const [loading,setLoading]=useState(true);
  const [error,setError]=useState("");
  const [search,setSearch]=useState("");
  const [selected,setSelected]=useState("");
  const [level,setLevel]=useState(1);
  const [hanzi,setHanzi]=useState("");
  const [pinyin,setPinyin]=useState("");
  const [meaning,setMeaning]=useState("");
  const [wordType,setWordType]=useState("");
  const [exZh,setExZh]=useState("");
  const [exPy,setExPy]=useState("");
  const [exVi,setExVi]=useState("");
  const [gTitle,setGTitle]=useState("");
  const [pattern,setPattern]=useState("");
  const [explanation,setExplanation]=useState("");
  const [examples,setExamples]=useState("[]");
  const [status,setStatus]=useState<WorkflowStatus>("draft");
  const [reviewNotes,setReviewNotes]=useState("");
  const [vocabReviewStatus,setVocabReviewStatus]=useState<"draft"|"needs_review"|"approved"|"rejected">("draft");
  const [sourceVerified,setSourceVerified]=useState(false);
  const [vocabReviewNotes,setVocabReviewNotes]=useState("");
  const [isAdmin,setIsAdmin]=useState(false);
  const [isEditor,setIsEditor]=useState(false);
  const [saving,setSaving]=useState(false);
  const [notice,setNotice]=useState("");

  const sb=useMemo(()=>createClient(),[]);
  const load=useCallback(async()=>{
    setLoading(true);setError("");
    try{
      const {data:{user},error:userError}=await sb.auth.getUser();
      if(userError)throw userError;
      if(!user)throw new Error("Phiên đăng nhập đã hết hạn.");
      const {data:roles,error:roleError}=await sb.from("user_roles").select("role").eq("user_id",user.id);
      if(roleError)throw roleError;
      const roleNames=(roles||[]).map(r=>r.role);
      setIsAdmin(roleNames.some(r=>r==="admin"||r==="superadmin"));
      setIsEditor(roleNames.includes("editor"));
      const [v,g]=await Promise.all([
        sb.from("vocabulary").select("id,hanzi,pinyin,meaning_vi,hsk_level,word_type,example_zh,example_pinyin,example_vi,is_published,workflow_status,workflow_review_notes,review_status,source_verified,review_notes").order("hsk_level").order("hanzi").limit(2000),
        sb.from("grammar_points").select("id,hsk_level,title,pattern,explanation_vi,examples,is_published,workflow_status,workflow_review_notes").order("hsk_level").order("title").limit(1000)
      ]);
      if(v.error)throw v.error;if(g.error)throw g.error;
      setWords((v.data||[]) as Vocab[]);setGrammar((g.data||[]) as Grammar[]);
    }catch(e){setError(e instanceof Error?e.message:"Không tải được CMS");}
    finally{setLoading(false);}
  },[sb]);
  useEffect(()=>{void load();},[load]);

  function clear(){
    setSelected("");setHanzi("");setPinyin("");setMeaning("");setWordType("");setExZh("");setExPy("");setExVi("");
    setGTitle("");setPattern("");setExplanation("");setExamples("[]");setLevel(1);setStatus("draft");setReviewNotes("");setVocabReviewStatus("draft");setSourceVerified(false);setVocabReviewNotes("");setNotice("");
  }
  function pickWord(id:string){
    const w=words.find(x=>x.id===id);if(!w)return;
    setSelected(id);setLevel(w.hsk_level);setHanzi(w.hanzi);setPinyin(w.pinyin);setMeaning(w.meaning_vi);
    setWordType(w.word_type||"");setExZh(w.example_zh||"");setExPy(w.example_pinyin||"");setExVi(w.example_vi||"");
    setStatus(w.workflow_status);setReviewNotes(w.workflow_review_notes||"");setVocabReviewStatus(w.review_status||"draft");setSourceVerified(!!w.source_verified);setVocabReviewNotes(w.review_notes||"");setNotice("");
  }
  function pickGrammar(id:string){
    const g=grammar.find(x=>x.id===id);if(!g)return;
    setSelected(id);setLevel(g.hsk_level);setGTitle(g.title);setPattern(g.pattern||"");setExplanation(g.explanation_vi);
    setExamples(JSON.stringify(g.examples||[],null,2));setStatus(g.workflow_status);setReviewNotes(g.workflow_review_notes||"");setNotice("");
  }
  const current=tab==="vocab"?words.find(x=>x.id===selected):grammar.find(x=>x.id===selected);
  const canEdit=!!isAdmin||(!!isEditor&&(!selected||status==="draft"));
  const list=tab==="vocab"
    ?words.filter(w=>!search||[w.hanzi,w.pinyin,w.meaning_vi].some(v=>v.toLowerCase().includes(search.toLowerCase())))
    :grammar.filter(g=>!search||[g.title,g.pattern||"",g.explanation_vi].some(v=>v.toLowerCase().includes(search.toLowerCase())));

  async function saveDraft(){
    if(saving)return;
    setSaving(true);setNotice("");
    try{
      if(!canEdit)throw new Error("Bạn không có quyền chỉnh sửa nội dung ở trạng thái này.");
      let row:Record<string, unknown>;
      if(tab==="vocab"){
        if(!hanzi.trim()||!pinyin.trim()||!meaning.trim())throw new Error("Cần điền chữ Hán, pinyin và nghĩa tiếng Việt.");
        row={hanzi:hanzi.trim(),pinyin:pinyin.trim(),meaning_vi:meaning.trim(),hsk_level:level,word_type:wordType.trim()||null,example_zh:exZh.trim()||null,example_pinyin:exPy.trim()||null,example_vi:exVi.trim()||null,is_published:false,workflow_status:"draft"};
        if(isAdmin){
          const previous=selected?words.find(w=>w.id===selected):undefined;
          const contentChanged=!!previous&&(
            previous.hanzi!==hanzi.trim()||previous.pinyin!==pinyin.trim()||previous.meaning_vi!==meaning.trim()||
            previous.hsk_level!==level||previous.word_type!==(wordType.trim()||null)||
            previous.example_zh!==(exZh.trim()||null)||previous.example_pinyin!==(exPy.trim()||null)||
            previous.example_vi!==(exVi.trim()||null)
          );
          row.review_status=contentChanged?"needs_review":vocabReviewStatus;
          row.source_verified=contentChanged?false:sourceVerified;
          row.review_notes=contentChanged?null:(vocabReviewNotes.trim()||null);
          if(contentChanged){setVocabReviewStatus("needs_review");setSourceVerified(false);setVocabReviewNotes("");}
        }
      }else{
        if(!gTitle.trim()||!explanation.trim())throw new Error("Cần tên cấu trúc và giải thích tiếng Việt.");
        const parsed=JSON.parse(examples);if(!Array.isArray(parsed))throw new Error("Examples phải là mảng JSON.");
        row={hsk_level:level,title:gTitle.trim(),pattern:pattern.trim()||null,explanation_vi:explanation.trim(),examples:parsed,is_published:false,workflow_status:"draft"};
      }
      const table=tab==="vocab"?"vocabulary":"grammar_points";
      if(selected){
        const {data,error}=await sb.from(table).update(row).eq("id",selected).eq("workflow_status",current?.workflow_status||status).select("id").maybeSingle();if(error)throw error;if(!data)throw new Error("Nội dung vừa được người khác cập nhật. Hãy tải lại trước khi lưu.");
      }else{
        const {data,error}=await sb.from(table).insert(row).select("id").single();if(error)throw error;setSelected(data.id);
      }
      setStatus("draft");setNotice("Đã lưu bản Draft. Nội dung chưa được công khai.");await load();
    }catch(e){setNotice(e instanceof Error?e.message:"Lưu thất bại");}
    finally{setSaving(false);}
  }
  async function transition(next:WorkflowStatus){
    if(saving||!selected||!current)return;
    setSaving(true);setNotice("");
    try{
      if(!isAdmin&&!(isEditor&&current.workflow_status==="draft"&&next==="review"))throw new Error("Vai trò hiện tại không được phép chuyển trạng thái này.");
      if(next==="published"&&(!isAdmin||current.workflow_status!=="approved"))throw new Error("Chỉ Admin/SuperAdmin được xuất bản sau khi nội dung đã Approved.");
      if(next==="published"&&tab==="vocab"&&((current as Vocab).review_status!=="approved"||!(current as Vocab).source_verified))throw new Error("Từ vựng chỉ được xuất bản khi kiểm duyệt chất lượng đã Approved và nguồn đã được xác minh.");
      if(next==="approved"&&(!isAdmin||current.workflow_status!=="review"))throw new Error("Chỉ Admin/SuperAdmin được duyệt nội dung đang chờ Review.");
      const {data:{user}}=await sb.auth.getUser();if(!user)throw new Error("Phiên đăng nhập đã hết hạn.");
      const patch:Record<string, unknown>={workflow_status:next,is_published:next==="published",workflow_review_notes:reviewNotes.trim()||null};
      if(next==="review"){patch.submitted_at=new Date().toISOString();patch.submitted_by=user.id;patch.workflow_reviewed_at=null;patch.workflow_reviewed_by=null;}
      if(next==="approved"||next==="draft"){patch.workflow_reviewed_at=new Date().toISOString();patch.workflow_reviewed_by=user.id;}
      const table=tab==="vocab"?"vocabulary":"grammar_points";
      const allowed:Record<WorkflowStatus,WorkflowStatus[]>={draft:["review"],review:["approved","draft"],approved:["published","draft"],published:["draft"]};if(!allowed[current.workflow_status].includes(next))throw new Error("Trạng thái đã thay đổi hoặc luồng chuyển không hợp lệ. Hãy tải lại dữ liệu.");const {data,error}=await sb.from(table).update(patch).eq("id",selected).eq("workflow_status",current.workflow_status).select("id").maybeSingle();if(error)throw error;if(!data)throw new Error("Nội dung vừa được người khác cập nhật. Tải lại dữ liệu rồi thử lại.");
      setStatus(next);setNotice("Đã chuyển trạng thái: "+statusLabel[next]+".");await load();
    }catch(e){setNotice(e instanceof Error?e.message:"Không thể chuyển trạng thái");}
    finally{setSaving(false);}
  }

  return <div className="min-h-screen bg-slate-50 md:flex"><AdminCMSSidebar/><main className="flex-1 min-w-0 max-w-7xl mx-auto p-4 sm:p-6 lg:p-9"><AdminGuard>
    <header><p className="text-emerald-700 text-xs tracking-[.2em] font-bold">ADMIN · CONTENT CMS</p><h1 className="text-3xl sm:text-4xl font-bold tracking-tight text-slate-900 mt-2">Quản lý từ vựng & ngữ pháp</h1><p className="text-slate-500 mt-2">Quy trình bắt buộc: Draft → Review → Approved → Published. Editor soạn và gửi duyệt; Admin/SuperAdmin duyệt và xuất bản.</p></header>
    <div className="flex flex-wrap gap-2 mt-5"><button disabled={saving} onClick={()=>{setTab("vocab");clear();}} className={`rounded-xl px-4 py-3 ${tab==="vocab"?"bg-emerald-700 text-white":"border bg-white"}`}>Từ vựng ({words.length})</button><button disabled={saving} onClick={()=>{setTab("grammar");clear();}} className={`rounded-xl px-4 py-3 ${tab==="grammar"?"bg-emerald-700 text-white":"border bg-white"}`}>Ngữ pháp ({grammar.length})</button></div>
    {loading?<p className="mt-6">Đang tải CMS...</p>:error?<p role="alert" className="mt-6 bg-amber-50 text-amber-800 p-4 rounded-xl">{error}</p>:<section className="grid lg:grid-cols-[340px_1fr] gap-5 mt-5">
      <div className="border bg-white rounded-2xl p-4"><input aria-label="Tìm nội dung" value={search} onChange={e=>setSearch(e.target.value)} placeholder="Tìm nội dung..." className="w-full border rounded-xl px-3 py-2"/><button onClick={clear} disabled={saving||(!isAdmin&&!isEditor)} className="w-full border rounded-xl px-3 py-2 mt-3 disabled:opacity-40">+ Tạo nội dung mới</button><div className="space-y-1 mt-3 max-h-[70vh] overflow-auto">{list.map(row=><button key={row.id} disabled={saving} onClick={()=>tab==="vocab"?pickWord(row.id):pickGrammar(row.id)} className={`w-full text-left rounded-lg p-2 ${selected===row.id?"bg-emerald-50 border":"hover:bg-slate-50"}`}><span className="block font-medium">{tab==="vocab"?(row as Vocab).hanzi+" · "+(row as Vocab).meaning_vi:(row as Grammar).title}</span><span className="text-xs text-slate-500">HSK {row.hsk_level} · {statusLabel[row.workflow_status]}{tab==="vocab"?" · QC: "+qualityLabel[(row as Vocab).review_status]:""}</span></button>)}</div></div>
      <div className="border bg-white rounded-2xl p-5"><div className="flex flex-wrap justify-between gap-2"><h2 className="font-semibold">{selected?"Chỉnh sửa":"Thêm"} {tab==="vocab"?"từ vựng":"mẫu ngữ pháp"}</h2><span className="text-xs rounded-full px-3 py-1 bg-slate-100">{statusLabel[status]}</span></div>
        <label className="block text-sm mt-4">HSK<select disabled={!canEdit||saving} value={level} onChange={e=>setLevel(Number(e.target.value))} className="block w-full border rounded-xl p-2 mt-1">{Array.from({length:9},(_,i)=><option key={i+1} value={i+1}>HSK {i+1}</option>)}</select></label>
        {tab==="vocab"?<><label className="block text-sm mt-3">Chữ Hán<input disabled={!canEdit||saving} value={hanzi} onChange={e=>setHanzi(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Pinyin<input disabled={!canEdit||saving} value={pinyin} onChange={e=>setPinyin(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Nghĩa tiếng Việt<input disabled={!canEdit||saving} value={meaning} onChange={e=>setMeaning(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Loại từ<input disabled={!canEdit||saving} value={wordType} onChange={e=>setWordType(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Ví dụ tiếng Trung<input disabled={!canEdit||saving} value={exZh} onChange={e=>setExZh(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Pinyin ví dụ<input disabled={!canEdit||saving} value={exPy} onChange={e=>setExPy(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Dịch ví dụ<input disabled={!canEdit||saving} value={exVi} onChange={e=>setExVi(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label></>:<><label className="block text-sm mt-3">Tên cấu trúc<input disabled={!canEdit||saving} value={gTitle} onChange={e=>setGTitle(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Pattern<input disabled={!canEdit||saving} value={pattern} onChange={e=>setPattern(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Giải thích<textarea disabled={!canEdit||saving} rows={4} value={explanation} onChange={e=>setExplanation(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><label className="block text-sm mt-3">Ví dụ JSON<textarea disabled={!canEdit||saving} rows={8} value={examples} onChange={e=>setExamples(e.target.value)} spellCheck={false} className="block w-full border rounded-xl p-2 mt-1 font-mono text-sm disabled:bg-slate-50"/></label></>}
        <label className="block text-sm mt-4">Ghi chú duyệt<textarea disabled={!isAdmin||saving} rows={2} value={reviewNotes} onChange={e=>setReviewNotes(e.target.value)} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50" placeholder="Nhận xét chất lượng học liệu..."/></label>
        {tab==="vocab"&&isAdmin&&<section className="mt-4 rounded-xl border border-amber-200 bg-amber-50/60 p-4"><h3 className="font-semibold text-sm text-amber-950">Kiểm duyệt chất lượng từ vựng (độc lập với luồng CMS)</h3><label className="block text-sm mt-3">Trạng thái kiểm duyệt chất lượng<select value={vocabReviewStatus} onChange={e=>setVocabReviewStatus(e.target.value as "draft"|"needs_review"|"approved"|"rejected")} disabled={!canEdit||saving} className="block w-full border rounded-xl p-2 mt-1"><option value="draft">Draft</option><option value="needs_review">Cần kiểm tra</option><option value="approved">Approved</option><option value="rejected">Rejected</option></select></label><label className="flex items-center gap-2 text-sm mt-3"><input type="checkbox" checked={sourceVerified} onChange={e=>setSourceVerified(e.target.checked)} disabled={!canEdit||saving}/> Nguồn dữ liệu đã được xác minh</label><label className="block text-sm mt-3">Ghi chú kiểm duyệt chất lượng<textarea rows={2} value={vocabReviewNotes} onChange={e=>setVocabReviewNotes(e.target.value)} disabled={!canEdit||saving} className="block w-full border rounded-xl p-2 mt-1 disabled:bg-slate-50"/></label><p className="text-xs text-amber-900 mt-2">Điều kiện Publish: trạng thái CMS là Approved, kiểm duyệt chất lượng là Approved, nguồn đã xác minh và đủ chữ Hán/Pinyin/nghĩa tiếng Việt. Mọi thay đổi nội dung sẽ tự hủy xác minh nguồn và đưa kiểm duyệt chất lượng về Chờ kiểm tra; cần rà soát lại trước khi xuất bản.</p></section>}
        <div className="flex flex-wrap gap-2 mt-4">{canEdit&&<button disabled={saving} onClick={()=>void saveDraft()} className="rounded-xl border px-4 py-3 disabled:opacity-50">Lưu Draft</button>}{selected&&status==="draft"&&(isEditor||isAdmin)&&<button disabled={saving} onClick={()=>void transition("review")} className="rounded-xl bg-sky-700 text-white px-4 py-3 disabled:opacity-50">Gửi Review</button>}{selected&&status==="review"&&isAdmin&&<><button disabled={saving} onClick={()=>void transition("approved")} className="rounded-xl bg-emerald-700 text-white px-4 py-3 disabled:opacity-50">Approve</button><button disabled={saving} onClick={()=>void transition("draft")} className="rounded-xl border border-amber-300 text-amber-800 px-4 py-3 disabled:opacity-50">Trả về Draft</button></>}{selected&&status==="approved"&&isAdmin&&<><button disabled={saving} onClick={()=>void transition("published")} className="rounded-xl bg-emerald-800 text-white px-4 py-3 disabled:opacity-50">Publish</button><button disabled={saving} onClick={()=>void transition("draft")} className="rounded-xl border border-amber-300 text-amber-800 px-4 py-3 disabled:opacity-50">Trả về Draft</button></>}{selected&&status==="published"&&isAdmin&&<button disabled={saving} onClick={()=>void transition("draft")} className="rounded-xl border border-amber-300 text-amber-800 px-4 py-3 disabled:opacity-50">Thu hồi về Draft</button>}</div>
        {notice&&<p role="status" className="text-sm mt-4 text-emerald-700">{notice}</p>}<p className="text-xs text-slate-500 mt-3">Nội dung chỉ hiển thị cho người học khi trạng thái Published. Thay đổi nội dung đã duyệt phải quay lại Draft để được rà soát lại.</p>
      </div>
    </section>}</AdminGuard></main></div>;
}
