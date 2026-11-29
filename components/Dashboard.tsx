import Sidebar from "./Sidebar";
const levels = Array.from({length:9},(_,i)=>i+1);
export default function Dashboard(){
 return <div className="md:flex min-h-screen"><Sidebar/><main className="flex-1 p-5 md:p-10 max-w-6xl">
  <header className="mb-8"><p className="text-blue-700 font-semibold">LIÊN HOA GLOBAL EDUCATION</p><h1 className="text-3xl font-bold mt-2">Chào mừng bạn đến với Liên Hoa HSK</h1><p className="text-slate-500 mt-2">Học tiếng Trung theo lộ trình từ HSK 1 đến HSK 9.</p></header>
  <section className="grid md:grid-cols-3 gap-4 mb-8">{[["Lộ trình","9 cấp độ HSK"],["Học tập","Từ vựng · Ngữ pháp · 4 kỹ năng"],["Theo dõi","Tiến độ học cá nhân"]].map(([a,b])=><div key={a} className="bg-white rounded-2xl border p-5 shadow-sm"><p className="text-slate-500">{a}</p><p className="font-semibold mt-2">{b}</p></div>)}</section>
  <h2 className="font-bold text-xl mb-4">Chọn cấp độ học</h2><div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3">{levels.map(n=><a href="/levels" key={n} className="bg-white rounded-2xl border p-5 hover:border-blue-400 hover:shadow-sm"><span className="text-blue-700 font-bold text-2xl">HSK {n}</span><p className="text-xs text-slate-500 mt-2">Lộ trình cấp độ {n}</p></a>)}</div>
  <div className="mt-8 bg-gradient-to-r from-blue-700 to-indigo-700 text-white p-6 rounded-2xl"><h3 className="font-semibold text-xl">Bắt đầu hành trình tiếng Trung</h3><p className="text-blue-100 mt-2">Bài học, luyện tập, kiểm tra và theo dõi tiến độ sẽ được phát triển theo từng giai đoạn.</p></div>
 </main></div>;
}