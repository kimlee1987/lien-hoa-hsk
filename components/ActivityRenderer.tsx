"use client";

import { useMemo, useState } from "react";

export type LessonActivity = {
  id: string;
  activity_type: string;
  title: string;
  instructions_vi: string | null;
  content: Record<string, unknown>;
  sort_order: number;
};

type Flashcard = {
  hanzi?: string;
  pinyin?: string;
  meaning_vi?: string;
  example_zh?: string;
  example_pinyin?: string;
  example_vi?: string;
};

function Flashcards({ items }: { items: Flashcard[] }) {
  const [index, setIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const current = items[index];
  if (!current) return <p className="text-sm text-slate-500">Hoạt động chưa có thẻ.</p>;
  const go = (next: number) => { setIndex(next); setFlipped(false); };
  return (
    <div className="mt-3">
      <div className="flex justify-between text-xs text-slate-500 mb-2" aria-live="polite"><span>Thẻ {index + 1}/{items.length}</span><span>{flipped ? "Mặt ví dụ" : "Mặt từ vựng"}</span></div>
      <button type="button" onClick={() => setFlipped((v) => !v)} aria-label={flipped ? "Hiện mặt từ vựng" : "Lật thẻ xem ví dụ"} className="w-full min-h-64 sm:min-h-72 rounded-2xl border border-emerald-200 bg-gradient-to-br from-white to-emerald-50 p-6 sm:p-8 text-center shadow-sm hover:shadow-md transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-emerald-700">
        {flipped ? <div className="space-y-3"><p className="text-3xl font-semibold text-slate-900">{current.example_zh || "—"}</p>{current.example_pinyin && <p className="text-emerald-700">{current.example_pinyin}</p>}{current.example_vi && <p className="text-slate-600">{current.example_vi}</p>}<span className="inline-block text-xs text-slate-400 pt-2">Nhấn để quay lại từ vựng</span></div> : <div className="space-y-3"><p className="text-5xl sm:text-6xl font-semibold text-slate-900">{current.hanzi || "—"}</p>{current.pinyin && <p className="text-lg text-emerald-700">{current.pinyin}</p>}{current.meaning_vi && <p className="text-lg text-slate-600">{current.meaning_vi}</p>}<span className="inline-block text-xs text-slate-400 pt-2">Nhấn để xem ví dụ</span></div>}
      </button>
      <div className="grid grid-cols-3 gap-2 mt-3"><button type="button" onClick={() => go(Math.max(0,index-1))} disabled={index===0} className="rounded-xl border px-3 py-2 text-sm disabled:opacity-40">Trước</button><button type="button" onClick={() => setFlipped(v=>!v)} className="rounded-xl bg-emerald-700 text-white px-3 py-2 text-sm">Lật thẻ</button><button type="button" onClick={() => go(Math.min(items.length-1,index+1))} disabled={index===items.length-1} className="rounded-xl border px-3 py-2 text-sm disabled:opacity-40">Tiếp</button></div>
    </div>
  );
}

function Quiz({ items, activityId, onResult }: { items: Record<string, unknown>[]; activityId: string; onResult?: (score: number, total: number) => void }) {
  const [answers, setAnswers] = useState<Record<number, number>>({});
  const [submitted, setSubmitted] = useState(false);
  const valid = items.filter((item) => Array.isArray(item.options) && Number.isInteger(item.answer_index));
  const score = valid.reduce((sum,item,i)=>sum+(answers[i]===item.answer_index?1:0),0);
  return <div className="mt-3 space-y-4">{valid.map((item,i)=>{const isCorrect=answers[i]===item.answer_index;return <fieldset key={i} className="rounded-xl border p-4"><legend className="font-medium">{i+1}. {String(item.question||"Câu hỏi")}</legend><div className="mt-3 space-y-2">{(item.options as string[]).map((option,j)=><label key={j} className="flex gap-2 items-start rounded-lg bg-slate-50 p-3 text-sm cursor-pointer"><input type="radio" name={`quiz-${activityId}-${i}`} checked={answers[i]===j} disabled={submitted} onChange={()=>setAnswers(old=>({...old,[i]:j}))} className="mt-0.5"/><span>{option}</span></label>)}</div>{submitted&&<div className={`mt-3 rounded-lg p-3 text-sm ${isCorrect?"bg-emerald-50 text-emerald-800":"bg-amber-50 text-amber-900"}`} role="status"><p className="font-medium">{isCorrect?"Chính xác!":"Chưa đúng — hãy xem lại đáp án."}</p><p className="mt-1">Đáp án: {String((item.options as string[])[Number(item.answer_index)]??"")}</p>{typeof item.explanation_vi==="string"&&item.explanation_vi&&<p className="mt-1">{item.explanation_vi}</p>}</div>}</fieldset>})}{!submitted?<button type="button" onClick={()=>{setSubmitted(true);onResult?.(score,valid.length)}} disabled={valid.length===0||valid.some((_,i)=>answers[i]===undefined)} className="rounded-xl bg-emerald-700 text-white px-4 py-2.5 disabled:opacity-40">Kiểm tra đáp án</button>:<div className="rounded-xl bg-emerald-50 p-4 text-emerald-800">Kết quả: {score}/{valid.length}<button type="button" onClick={()=>{setAnswers({});setSubmitted(false);onResult?.(0,0)}} className="ml-3 underline">Làm lại</button></div>}</div>;
}

function WritingPractice({ sentences }: { sentences: string[] }) {
  const [responses,setResponses]=useState<Record<number,string>>({});
  const [revealed,setRevealed]=useState<Record<number,boolean>>({});
  return <div className="mt-3 space-y-4">{sentences.map((sentence,i)=><section key={i} className="rounded-xl border p-4"><p className="font-medium">Câu {i+1}</p><label htmlFor={`writing-response-${i}`} className="block text-sm text-slate-600 mt-2">Hãy tự viết câu tiếng Trung. Bài viết chỉ lưu trong phiên hiện tại, chưa đồng bộ tài khoản:</label><textarea id={`writing-response-${i}`} value={responses[i]||""} onChange={e=>setResponses(old=>({...old,[i]:e.target.value}))} rows={2} placeholder="Nhập câu tiếng Trung tại đây…" className="mt-2 w-full rounded-lg border p-3 text-lg focus-visible:outline focus-visible:outline-2 focus-visible:outline-emerald-700"/><div className="flex flex-wrap gap-2 mt-3"><button type="button" onClick={()=>setRevealed(old=>({...old,[i]:!old[i]}))} className="rounded-lg border px-3 py-2 text-sm">{revealed[i]?"Ẩn câu mẫu":"Xem câu mẫu"}</button><button type="button" onClick={()=>setResponses(old=>({...old,[i]:""}))} className="rounded-lg border px-3 py-2 text-sm">Xóa bài viết</button></div>{revealed[i]&&<p className="mt-3 rounded-lg bg-emerald-50 p-3 text-xl" aria-live="polite">Câu mẫu: {sentence}</p>}</section>)}</div>;
}

function Matching({ pairs }: { pairs: {zh?:string;vi?:string}[] }) {
  const [selected,setSelected]=useState<number|null>(null);
  const [matches,setMatches]=useState<number[]>([]);
  const [feedback,setFeedback]=useState("");
  const options=useMemo(()=>{const shuffled=pairs.map((p,i)=>({text:p.vi||"",original:i}));for(let i=shuffled.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[shuffled[i],shuffled[j]]=[shuffled[j],shuffled[i]];}return shuffled;},[pairs]);
  const complete=matches.length===pairs.length&&pairs.length>0;
  function chooseRight(original:number){if(selected===null)return;if(original===selected){setMatches(old=>old.includes(original)?old:[...old,original]);setFeedback("Ghép đúng!");setSelected(null)}else setFeedback("Chưa khớp. Hãy thử lựa chọn khác.");}
  return <div className="mt-3 space-y-3"><p className="text-sm text-slate-600">Chọn từ tiếng Trung bên trái, sau đó chọn nghĩa tiếng Việt tương ứng bên phải.</p><div className="grid sm:grid-cols-2 gap-3"><div className="space-y-2"><p className="font-medium text-sm">Tiếng Trung</p>{pairs.map((p,i)=><button key={i} type="button" disabled={matches.includes(i)} onClick={()=>{setSelected(i);setFeedback("")}} className={`w-full rounded-lg border p-3 text-left text-lg disabled:opacity-40 ${selected===i?"border-emerald-600 bg-emerald-50 ring-1 ring-emerald-600":""}`}>{p.zh||"—"}{matches.includes(i)&&<span className="ml-2 text-xs text-emerald-700">✓</span>}</button>)}</div><div className="space-y-2"><p className="font-medium text-sm">Nghĩa tiếng Việt</p>{options.map(opt=><button key={opt.original} type="button" disabled={matches.includes(opt.original)||selected===null} onClick={()=>chooseRight(opt.original)} className="w-full rounded-lg border p-3 text-left text-sm disabled:opacity-40">{opt.text}{matches.includes(opt.original)&&<span className="ml-2 text-emerald-700">✓</span>}</button>)}</div></div><p className="text-sm min-h-5" aria-live="polite">{complete?"Hoàn thành! Bạn đã ghép đúng tất cả.":feedback}</p><button type="button" onClick={()=>{setSelected(null);setMatches([]);setFeedback("")}} className="rounded-lg border px-3 py-2 text-sm">Làm lại</button></div>;
}

function SpeakingPractice({ prompts }: { prompts: string[] }) {
  const [checked,setChecked]=useState<Record<number,boolean>>({});
  return <div className="mt-3 space-y-3"><p className="text-sm text-slate-600">Luyện nói trực tiếp theo gợi ý. Không ghi âm hay gửi giọng nói; bạn tự đánh dấu khi đã luyện xong.</p>{prompts.map((prompt,i)=><label key={i} className="flex items-start gap-3 rounded-xl border p-3"><input type="checkbox" checked={!!checked[i]} onChange={e=>setChecked(old=>({...old,[i]:e.target.checked}))} className="mt-1"/><span><span className="block font-medium">Lượt {i+1}</span><span className="block text-sm mt-1">{prompt}</span><span className="block text-xs text-slate-500 mt-1">Tự kiểm tra: phát âm rõ, đúng thanh điệu, nói đủ câu.</span></span></label>)}</div>;
}

export default function ActivityRenderer({ activity, onQuizResult }: { activity: LessonActivity; onQuizResult?: (activityId: string, score: number, total: number) => void }) {
  const content=useMemo(()=>activity.content||{},[activity.content]);
  const items=useMemo(()=>Array.isArray(content.items)?content.items as Record<string,unknown>[]:[],[content]);
  return <article className="border bg-white rounded-2xl p-4 sm:p-5"><header><p className="text-xs font-semibold tracking-wider text-emerald-700 uppercase">{activity.activity_type}</p><h3 className="font-semibold text-lg mt-1">{activity.title}</h3>{activity.instructions_vi&&<p className="text-sm text-slate-500 mt-2">{activity.instructions_vi}</p>}</header>
    {activity.activity_type==="flashcards"&&<Flashcards items={items as Flashcard[]}/>}
    {activity.activity_type==="quiz"&&<Quiz items={items} activityId={activity.id} onResult={(score,total)=>onQuizResult?.(activity.id,score,total)}/>}
    {activity.activity_type==="reading"&&<div className="mt-3 rounded-xl bg-slate-50 p-4 space-y-2">{typeof content.text_zh==="string"&&<p className="text-2xl leading-relaxed">{content.text_zh}</p>}{typeof content.text_pinyin==="string"&&<p className="text-emerald-700">{content.text_pinyin}</p>}{typeof content.text_vi==="string"&&<p className="text-slate-600">{content.text_vi}</p>}</div>}
    {activity.activity_type==="speaking"&&Array.isArray(content.prompts_vi)&&<SpeakingPractice prompts={content.prompts_vi as string[]}/>}
    {activity.activity_type==="writing"&&Array.isArray(content.sentences)&&<WritingPractice sentences={content.sentences as string[]}/>}
    {activity.activity_type==="matching"&&Array.isArray(content.pairs)&&<Matching pairs={content.pairs as {zh?:string;vi?:string}[]}/>}{!["flashcards","quiz","reading","speaking","writing","matching"].includes(activity.activity_type)&&<p role="status" className="mt-3 rounded-lg bg-amber-50 p-3 text-sm text-amber-800">Loại hoạt động này chưa được hỗ trợ hiển thị. Vui lòng báo quản trị viên rà soát nội dung trước khi sử dụng.</p>}
  </article>;
}
