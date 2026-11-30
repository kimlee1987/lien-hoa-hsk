import Link from "next/link";
import Sidebar from "@/components/Sidebar";

const skills = [
  { title: "Nghe", subtitle: "Listening", description: "Làm quen nghe từ, câu ngắn và hội thoại theo cấp độ. Bộ bài nghe có âm thanh và bài kiểm tra đang được phát triển.", status: "Đang phát triển", href: "/vocabulary", action: "Ôn từ vựng nền tảng", icon: "耳" },
  { title: "Nói", subtitle: "Speaking", description: "Luyện phản xạ giao tiếp, mẫu câu và hội thoại có hướng dẫn. Chưa có chấm phát âm tự động.", status: "Đang phát triển", href: "/grammar", action: "Xem mẫu câu", icon: "口" },
  { title: "Đọc", subtitle: "Reading", description: "Đọc từ và cấu trúc ngắn, tiến tới đoạn văn theo cấp độ. Kho bài đọc chuẩn hóa chưa được đưa vào.", status: "Đang phát triển", href: "/vocabulary", action: "Tra cứu từ", icon: "读" },
  { title: "Viết", subtitle: "Writing", description: "Mở công cụ luyện viết chữ Hán hiện có: vẽ chữ, luyện theo mẫu, ghi nhớ và xem hướng dẫn thứ tự nét.", status: "Prototype", href: "/writing", action: "Mở luyện viết", icon: "写" },
];

export default function Skills() {
  return <div className="md:flex min-h-screen"><Sidebar/><main className="p-5 md:p-8 flex-1 max-w-6xl">
    <header><p className="text-sm font-semibold text-blue-700">HSK 1–9 · Bốn kỹ năng</p><h1 className="text-3xl font-bold mt-2">Luyện 4 kỹ năng</h1><p className="text-slate-600 mt-2 max-w-2xl">Chọn kỹ năng để xem nội dung nền tảng đã có hoặc các module đang xây dựng. Các bài tập mẫu chưa thay thế chương trình đã được thẩm định.</p></header>
    <section className="grid sm:grid-cols-2 gap-4 mt-7">{skills.map(skill=><article key={skill.title} className="rounded-2xl border bg-white p-5 flex flex-col gap-3">
      <div className="flex justify-between items-start gap-3"><div className="flex gap-3 items-center"><span aria-hidden="true" className="grid place-items-center rounded-xl bg-blue-50 text-blue-800 font-bold text-2xl w-12 h-12">{skill.icon}</span><div><h2 className="text-xl font-semibold">{skill.title}</h2><p className="text-xs text-slate-500">{skill.subtitle}</p></div></div><span className="text-xs rounded-full bg-slate-100 text-slate-600 px-2.5 py-1">{skill.status}</span></div>
      <p className="text-sm text-slate-600 leading-6">{skill.description}</p><Link href={skill.href} className="mt-auto inline-flex w-fit rounded-lg border border-blue-200 px-3 py-2 text-sm font-medium text-blue-700 hover:bg-blue-50">{skill.action} →</Link>
    </article>)}</section>
    <p className="text-xs text-slate-500 mt-6">Trạng thái module được ghi đúng theo mức triển khai hiện tại; nội dung mẫu cần rà soát trước khi dùng làm giáo trình chính thức.</p>
  </main></div>;
}
