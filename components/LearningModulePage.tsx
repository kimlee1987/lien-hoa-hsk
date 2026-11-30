import Sidebar from "@/components/Sidebar";
type Item = { title:string; description:string; steps:string[]; practice:string };
type Props = { title:string; subtitle:string; description:string; items:Item[] };
export default function LearningModulePage({title,subtitle,description,items}:Props) {
  return (
    <div className="md:flex min-h-screen">
      <Sidebar />
      <main className="flex-1 p-5 sm:p-8 max-w-6xl">
        <header className="mb-7">
          <p className="text-emerald-700 font-semibold text-sm">{subtitle}</p>
          <h1 className="text-3xl font-bold mt-2">{title}</h1>
          <p className="text-slate-600 mt-2 max-w-3xl">{description}</p>
        </header>
        <section className="grid sm:grid-cols-2 gap-4">
          {items.map((item,index) => (
            <article key={item.title} className="bg-white border rounded-2xl p-5">
              <div className="text-xs font-semibold text-emerald-700">BƯỚC {index+1}</div>
              <h2 className="text-lg font-semibold mt-2">{item.title}</h2>
              <p className="text-slate-500 text-sm mt-2">{item.description}</p>
              <ul className="mt-3 space-y-2 text-sm text-slate-700">
                {item.steps.map(step => <li key={step} className="flex gap-2"><span className="text-emerald-700">•</span>{step}</li>)}
              </ul>
              <div className="mt-4 rounded-xl bg-emerald-50 p-3 text-sm text-emerald-900"><strong>Thực hành:</strong> {item.practice}</div>
            </article>
          ))}
        </section>
        <p className="text-xs text-slate-400 mt-7">Các nội dung là hướng dẫn và bài tập mẫu; cần bổ sung học liệu đã kiểm duyệt để triển khai học chính thức.</p>
      </main>
    </div>
  );
}
