"use client";
import { useState, useEffect } from "react";
import Sidebar from "@/components/Sidebar";
import { createClient } from "@/lib/supabase/client";

type QuizQuestion = [hanzi: string, pinyin: string, meaning: string, options: string[]];

const demoQuiz: QuizQuestion[] = [
  ["你好","nǐ hǎo","xin chào",["xin chào","tạm biệt","cảm ơn","sách"]],
  ["我","wǒ","tôi, mình",["bạn","tôi, mình","người","giáo viên"]],
  ["你","nǐ","bạn",["cô ấy","anh ấy","bạn","học sinh"]],
  ["是","shì","là",["không","có","ở","là"]],
  ["不","bù","không",["không","xin vui lòng","tốt","ngày mai"]],
  ["有","yǒu","có",["đi","có","đọc","tạm biệt"]],
  ["老师","lǎoshī","giáo viên",["sách","Trung Quốc","giáo viên","sinh viên"]],
  ["学生","xuésheng","học sinh, sinh viên",["học sinh, sinh viên","giáo viên","người","cảm ơn"]],
  ["谢谢","xièxie","cảm ơn",["xin chào","cảm ơn","tạm biệt","mời ngồi"]],
  ["再见","zàijiàn","tạm biệt",["có","tốt","tạm biệt","xin chào"]],
];
export default function VocabularyQuiz() {
  const [quiz,setQuiz] = useState<QuizQuestion[]>(demoQuiz);
  const [dataNotice,setDataNotice] = useState("");
  const [hskLevel,setHskLevel]=useState(1);
  const [saveStatus,setSaveStatus]=useState("");
  const [quizStartedAt,setQuizStartedAt]=useState("");
  const [saving,setSaving]=useState(false);
  const [started,setStarted] = useState(false);
  const [index,setIndex] = useState(0);
  const [answers,setAnswers] = useState<(string|null)[]>(Array(quiz.length).fill(null));
  useEffect(() => {
    let active = true;
    async function loadQuizFromDb() {
      try {
        const supabase = createClient();
        const { data, error } = await supabase.from("vocabulary").select("hanzi,pinyin,meaning_vi,hsk_level").eq("is_published", true).order("hsk_level").order("hanzi").limit(1000);
        if (error) throw error;
        const rows = (data || []).filter((row) => row.hanzi && row.meaning_vi);
        if (active && rows.length >= 4) {
          const questions: QuizQuestion[] = rows.map((row, index) => {
            const pool = rows.filter((candidate) => candidate.meaning_vi !== row.meaning_vi);
            const distractors: string[] = [];
            for (let offset = 0; offset < pool.length && distractors.length < 3; offset++) {
              const candidate = pool[(index + offset) % pool.length];
              if (!distractors.includes(candidate.meaning_vi)) distractors.push(candidate.meaning_vi);
            }
            const options = [row.meaning_vi, ...distractors];
            return [row.hanzi, row.pinyin || "", row.meaning_vi, options] as QuizQuestion;
          }).filter((question) => question[3].length >= 2);
          if (active && questions.length >= 4) { setQuiz(questions); setHskLevel(Number(rows[0].hsk_level)||1); setAnswers(Array(questions.length).fill(null)); setDataNotice("Câu hỏi đang tạo từ từ vựng đã xuất bản trên Supabase."); }
        } else if (active) setDataNotice("Chưa đủ từ vựng để tạo quiz động; đang dùng bộ quiz mẫu.");
      } catch { if (active) setDataNotice("Không tải được từ Supabase; đang dùng quiz mẫu."); }
    }
    loadQuizFromDb();
    return () => { active = false; };
  }, []);
  const [finished,setFinished] = useState(false);
  const score=answers.reduce((sum,a,i)=>sum+(a===quiz[i][2]?1:0),0);
  const q=quiz[index];
  const selected=answers[index];
  function choose(option:string) {
    if(selected!==null || finished) return;
    setAnswers(prev=>prev.map((a,i)=>i===index?option:a));
  }
  async function next() {
    if(index!==quiz.length-1){setIndex(i=>i+1);return;}
    setFinished(true);setSaving(true);setSaveStatus("");
    try{const sb=createClient();const {data:{user}}=await sb.auth.getUser();if(!user){setSaveStatus("Đã chấm điểm trên thiết bị; đăng nhập để lưu kết quả.");return;}const {error}=await sb.from("exam_attempts").insert({user_id:user.id,hsk_level:hskLevel,exam_type:"vocabulary_quiz",score:Math.round(score/quiz.length*100),total_questions:quiz.length,correct_answers:score,answers:quiz.map((q,i)=>({question:q[0],pinyin:q[1],expected:q[2],selected:answers[i],correct:answers[i]===q[2]})),started_at:quizStartedAt||new Date().toISOString(),finished_at:new Date().toISOString()});if(error)throw error;setSaveStatus("Đã lưu kết quả quiz vào Supabase.");}catch(e){setSaveStatus("Không lưu kết quả: "+(e instanceof Error?e.message:"lỗi"));}finally{setSaving(false)}
  }
  function restart() {
    setIndex(0); setAnswers(Array(quiz.length).fill(null)); setFinished(false); setStarted(true); setQuizStartedAt(new Date().toISOString()); setSaveStatus("");
  }
  return <div className="min-h-screen bg-slate-50 md:flex"><Sidebar/><main className="flex-1 min-w-0 max-w-5xl mx-auto p-4 sm:p-6 lg:p-9">
    <header className="mb-6"><p className="text-blue-700 text-xs tracking-[.2em] font-bold">KIỂM TRA NHANH</p><h1 className="text-3xl sm:text-4xl font-bold tracking-tight text-slate-900 mt-2">Trắc nghiệm từ vựng HSK 1–9</h1><p className="text-slate-500 mt-2">Câu hỏi chọn nghĩa tiếng Việt từ dữ liệu từ vựng HSK đã xuất bản; có bộ mẫu khi dữ liệu chưa sẵn sàng.</p></header>
    {!started ? <section className="border bg-white rounded-2xl p-6 shadow-sm"><h2 className="text-xl font-semibold">Bài kiểm tra {quiz.length} câu</h2>{dataNotice && <p className="text-sm text-slate-500 mt-2" role="status">{dataNotice}</p>}<ul className="list-disc pl-5 text-slate-600 mt-3 space-y-1"><li>Mỗi câu có 4 lựa chọn.</li><li>Chọn đáp án để xem phản hồi.</li><li>Kết quả tính trên 10 điểm.</li></ul><button onClick={()=>{setStarted(true);setQuizStartedAt(new Date().toISOString());}} className="mt-5 rounded-xl bg-blue-700 text-white px-5 py-3 font-medium">Bắt đầu kiểm tra</button></section>
    : finished ? <section className="border bg-white rounded-2xl p-6 shadow-sm"><div className="text-center"><p className="text-sm text-slate-500">Hoàn thành bài kiểm tra</p><h2 className="text-4xl font-bold text-blue-700 mt-2">{score}/{quiz.length}</h2><p className="text-lg font-medium mt-2">{score===quiz.length?"Xuất sắc! Bạn đã trả lời đúng tất cả.":score>=7?"Tốt! Hãy ôn thêm những câu chưa chính xác.":"Hãy ôn lại từ vựng và thử lại nhé."}</p>{saveStatus&&<p role="status" className="text-sm text-slate-500 mt-3">{saveStatus}</p>}<div className="h-3 bg-slate-100 rounded-full overflow-hidden mt-5"><div className="h-full bg-blue-600" style={{width:`${score/quiz.length*100}%`}}/></div></div><h3 className="font-semibold mt-6">Ôn lại câu trả lời</h3><div className="space-y-2 mt-3">{quiz.map((item,i)=><div key={item[0]} className={`rounded-xl border p-3 ${answers[i]===item[2]?"border-emerald-200 bg-emerald-50":"border-rose-200 bg-rose-50"}`}><p className="font-medium">{i+1}. {item[0]} — {item[1]}</p><p className="text-sm mt-1">Bạn chọn: {answers[i] ?? "Chưa trả lời"}</p><p className="text-sm font-medium">Đáp án: {item[2]}</p></div>)}</div><div className="text-center"><button disabled={saving} onClick={restart} className="mt-6 rounded-xl bg-blue-700 text-white px-5 py-3 font-medium">Làm lại bài kiểm tra</button></div></section>
    : <section className="border bg-white rounded-2xl p-5 sm:p-7 shadow-sm"><div className="flex justify-between text-sm text-slate-500"><span>Câu {index+1}/{quiz.length}</span><span>Điểm tạm: {score}</span></div><div className="h-2 bg-slate-100 rounded-full overflow-hidden mt-3"><div className="h-full bg-blue-600 transition-all" style={{width:`${(index+1)/quiz.length*100}%`}}/></div><div className="text-center py-8"><p className="text-slate-500">Chọn nghĩa đúng</p><h2 className="text-5xl font-bold text-blue-700 mt-3">{q[0]}</h2><p className="text-lg text-slate-500 mt-2">{q[1]}</p></div><div className="grid sm:grid-cols-2 gap-3">{(q[3] as string[]).map(option=>{const correct=option===q[2],isSelected=selected===option;const style=selected===null?"border hover:border-blue-400 hover:bg-blue-50":correct?"border-emerald-400 bg-emerald-50 text-emerald-800":isSelected?"border-rose-400 bg-rose-50 text-rose-800":"border opacity-70";return <button key={option} disabled={selected!==null} onClick={()=>choose(option)} className={`rounded-xl p-4 text-left font-medium transition ${style}`}>{option}{selected!==null&&correct?" ✓":isSelected&&!correct?" ✗":""}</button>;})}</div>{selected!==null&&<div className="mt-5 rounded-xl bg-slate-50 p-4" role="status"><p className="font-semibold">{selected===q[2]?"Chính xác!":"Chưa chính xác."}</p><p className="text-sm text-slate-600 mt-1">Đáp án đúng: {q[2]}</p><button onClick={next} className="mt-4 rounded-xl bg-blue-700 text-white px-5 py-3 font-medium">{index===quiz.length-1?"Xem kết quả":"Câu tiếp theo"}</button></div>}</section>}
  </main></div>;
}
