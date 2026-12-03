import Link from "next/link";
import Sidebar from "./Sidebar";

const modules=[
 {href:"/roadmap",title:"Lộ trình HSK 1–9",detail:"Xây dựng lộ trình học theo cấp độ",icon:"🧭",tag:"Lộ trình",tone:"bg-emerald-50"},
 {href:"/vocabulary",title:"Từ vựng & Flashcard",detail:"Học từ, ví dụ và flashcard",icon:"📚",tag:"Từ vựng",tone:"bg-blue-50"},
 {href:"/grammar",title:"Ngữ pháp",detail:"Mẫu câu và cấu trúc theo cấp độ",icon:"🧩",tag:"Ngữ pháp",tone:"bg-violet-50"},
 {href:"/skills",title:"Trung tâm 4 kỹ năng",detail:"Nghe · Nói · Đọc · Viết",icon:"🎧",tag:"Kỹ năng",tone:"bg-amber-50"},
 {href:"/writing",title:"Luyện viết chữ Hán",detail:"Bộ thủ, thứ tự nét và luyện nhớ",icon:"✍️",tag:"Viết",tone:"bg-rose-50"},
 {href:"/quiz",title:"Trắc nghiệm",detail:"Củng cố kiến thức qua câu hỏi",icon:"🎯",tag:"Luyện tập",tone:"bg-cyan-50"},
 {href:"/mock-exams",title:"Thi thử HSK",detail:"Mô phỏng bài thi và xem kết quả",icon:"📝",tag:"Đánh giá",tone:"bg-indigo-50"},
 {href:"/progress",title:"Tiến độ học tập",detail:"Theo dõi lịch sử và hoạt động",icon:"📈",tag:"Tiến độ",tone:"bg-green-50"},
 {href:"/ai-tutor",title:"AI Tutor",detail:"Trợ lý học tập theo nhu cầu",icon:"🤖",tag:"AI",tone:"bg-slate-100"},
];
const levels=Array.from({length:9},(_,i)=>i+1);

export default function Dashboard(){
 return <div className="min-h-screen bg-slate-50 md:flex"><Sidebar/><main id="main-content" className="flex-1 min-w-0 p-4 sm:p-6 lg:p-9 max-w-7xl mx-auto w-full">
  <header className="flex flex-wrap items-center justify-between gap-4 mb-7">
   <div><p className="text-emerald-700 font-semibold text-xs sm:text-sm tracking-widest">LIÊN HOA GLOBAL EDUCATION · SMART CHINESE</p><h1 className="text-3xl sm:text-4xl font-bold mt-2 tracking-tight text-slate-900">Chào mừng đến Liên Hoa HSK</h1><p className="text-slate-500 mt-2">Bắt đầu hành trình tiếng Trung với lộ trình HSK 1–9.</p></div>
   <Link href="/roadmap" className="rounded-xl bg-emerald-700 text-white px-5 py-3 font-semibold shadow-sm hover:bg-emerald-800 focus-visible:outline-emerald-600">Bắt đầu học <span aria-hidden>→</span></Link>
  </header>
  <section aria-labelledby="journey-heading" className="rounded-[28px] overflow-hidden bg-gradient-to-br from-emerald-950 via-emerald-800 to-teal-700 text-white p-6 sm:p-9 mb-7 relative">
   <div aria-hidden className="absolute -right-16 -top-20 w-64 h-64 rounded-full border border-white/10"/><div aria-hidden className="absolute right-12 bottom-0 w-40 h-40 rounded-full bg-white/5"/>
   <div className="relative flex flex-wrap justify-between items-center gap-6"><div className="max-w-2xl"><span className="text-emerald-200 text-xs tracking-[.2em] font-semibold">YOUR LEARNING JOURNEY</span><h2 id="journey-heading" className="text-2xl sm:text-3xl font-bold mt-3">Một nền tảng · Chín cấp độ · Bốn kỹ năng</h2><p className="text-emerald-50/80 mt-3 leading-7">Học theo lộ trình, luyện tập mỗi ngày, củng cố kiến thức bằng ôn tập thông minh và thi thử.</p><Link href="/roadmap" className="inline-flex mt-5 bg-white text-emerald-900 font-semibold rounded-xl px-4 py-2.5 hover:bg-emerald-50">Khám phá lộ trình <span aria-hidden>↗</span></Link></div>
    <div className="grid grid-cols-3 gap-2 sm:gap-3"><div className="bg-white/10 border border-white/10 rounded-2xl p-4 min-w-[82px] text-center"><div className="text-3xl font-bold">9</div><div className="text-xs text-emerald-100 mt-1">Cấp độ</div></div><div className="bg-white/10 border border-white/10 rounded-2xl p-4 min-w-[82px] text-center"><div className="text-3xl font-bold">4</div><div className="text-xs text-emerald-100 mt-1">Kỹ năng</div></div><div className="bg-white/10 border border-white/10 rounded-2xl p-4 min-w-[82px] text-center"><div className="text-3xl font-bold">AI</div><div className="text-xs text-emerald-100 mt-1">Tutor</div></div></div>
   </div>
  </section>
  <section aria-label="Tổng quan chương trình" className="grid sm:grid-cols-2 xl:grid-cols-4 gap-3 mb-8">
   <div className="bg-white border rounded-2xl p-4"><p className="text-xs uppercase tracking-wide text-slate-400">Lộ trình</p><p className="font-semibold mt-2 text-slate-800">HSK 1–9</p><p className="text-xs text-slate-500 mt-1">9 cấp độ có định hướng</p></div>
   <div className="bg-white border rounded-2xl p-4"><p className="text-xs uppercase tracking-wide text-slate-400">Học liệu</p><p className="font-semibold mt-2 text-slate-800">Từ vựng · Ngữ pháp</p><p className="text-xs text-slate-500 mt-1">Tra cứu và ôn luyện</p></div>
   <div className="bg-white border rounded-2xl p-4"><p className="text-xs uppercase tracking-wide text-slate-400">Kỹ năng</p><p className="font-semibold mt-2 text-slate-800">Nghe · Nói · Đọc · Viết</p><p className="text-xs text-slate-500 mt-1">Luyện tập theo mục tiêu</p></div>
   <div className="bg-white border rounded-2xl p-4"><p className="text-xs uppercase tracking-wide text-slate-400">Phương pháp</p><p className="font-semibold mt-2 text-slate-800">Review · Practice · Test</p><p className="text-xs text-slate-500 mt-1">Ôn tập và đánh giá</p></div>
  </section>
  <section aria-labelledby="modules-heading"><div className="flex flex-wrap items-end justify-between gap-3 mb-4"><div><h2 id="modules-heading" className="text-xl font-bold text-slate-900">Trung tâm học tập</h2><p className="text-sm text-slate-500 mt-1">Chọn module để tiếp tục hành trình</p></div></div>
   <div className="grid sm:grid-cols-2 xl:grid-cols-3 gap-4">{modules.map(m=><Link href={m.href} key={m.href} className="group bg-white border border-slate-200 rounded-2xl p-5 hover:border-emerald-300 hover:shadow-md transition-all focus-visible:outline-emerald-600"><div className="flex items-start justify-between gap-3"><span aria-hidden className={m.tone+" rounded-2xl w-12 h-12 grid place-items-center text-2xl"}>{m.icon}</span><span className="rounded-full bg-slate-100 text-slate-600 px-2.5 py-1 text-xs font-medium">{m.tag}</span></div><h3 className="font-semibold text-lg mt-4 group-hover:text-emerald-800">{m.title}</h3><p className="text-sm text-slate-500 mt-2 leading-6">{m.detail}</p><p className="text-sm text-emerald-700 font-medium mt-4">Mở module <span aria-hidden>→</span></p></Link>)}</div>
  </section>
  <section aria-labelledby="levels-heading" className="mt-9"><div className="mb-4"><h2 id="levels-heading" className="text-xl font-bold text-slate-900">Chọn cấp độ HSK</h2><p className="text-sm text-slate-500 mt-1">Chọn cấp độ để xem lộ trình và nội dung học</p></div><div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3">{levels.map(n=><Link href={"/roadmap?hsk="+n} key={n} className="bg-white rounded-2xl border p-4 sm:p-5 hover:border-emerald-400 hover:shadow-sm transition focus-visible:outline-emerald-600"><span className="text-emerald-800 font-bold text-xl sm:text-2xl">HSK {n}</span><p className="text-xs text-slate-500 mt-2">Cấp độ {n} <span aria-hidden>→</span></p></Link>)}</div></section>
  <footer className="mt-9 border-t pt-5 text-xs text-slate-400">Liên Hoa HSK · Smart Chinese Learning</footer>
 </main></div>;
}