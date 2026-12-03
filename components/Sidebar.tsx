"use client";
import Link from "next/link";
import {usePathname} from "next/navigation";
import {BookOpen,LayoutDashboard,Layers3,Languages,ClipboardCheck,Bot,GraduationCap,BrainCircuit,Pencil,Headphones,Mic2,BookText,ChartNoAxesCombined,RotateCcw,UserRound} from "lucide-react";

const groups=[
  {label:"Tổng quan",items:[{href:"/",label:"Dashboard",icon:LayoutDashboard}]},
  {label:"Học tập",items:[{href:"/roadmap",label:"Lộ trình HSK 1–9",icon:Layers3},{href:"/lessons",label:"Thư viện bài học",icon:BookOpen},{href:"/vocabulary",label:"Từ vựng",icon:Languages},{href:"/grammar",label:"Ngữ pháp",icon:GraduationCap},{href:"/writing",label:"Luyện viết chữ Hán",icon:Pencil}]},
  {label:"Kỹ năng",items:[{href:"/skills",label:"Trung tâm 4 kỹ năng",icon:BookOpen},{href:"/listening",label:"Luyện nghe",icon:Headphones},{href:"/speaking",label:"Luyện nói",icon:Mic2},{href:"/reading",label:"Luyện đọc",icon:BookText}]},
  {label:"Luyện tập",items:[{href:"/quiz",label:"Trắc nghiệm",icon:BrainCircuit},{href:"/mock-exams",label:"Thi thử",icon:ClipboardCheck},{href:"/smart-review",label:"Ôn tập thông minh",icon:RotateCcw},{href:"/progress",label:"Tiến độ",icon:ChartNoAxesCombined},{href:"/ai-tutor",label:"AI Tutor",icon:Bot}]},
  {label:"Tài khoản",items:[{href:"/account",label:"Đăng nhập / tài khoản",icon:UserRound},{href:"/profile",label:"Hồ sơ học tập",icon:UserRound},{href:"/subscription",label:"Gói học",icon:GraduationCap}]}
];

export default function Sidebar(){
  const pathname=usePathname();
  return (
    <aside aria-label="Điều hướng học tập" className="w-full md:w-64 md:shrink-0 bg-white border-b md:border-b-0 md:border-r border-slate-200 p-3 sm:p-4 md:p-5 md:min-h-screen md:sticky md:top-0 md:self-start">
      <Link href="/" className="flex items-center gap-3 mb-3 md:mb-6">
        <div className="w-10 h-10 rounded-xl bg-emerald-800 text-white grid place-items-center font-bold">LH</div>
        <div><div className="font-bold text-lg text-emerald-900">LIÊN HOA HSK</div><div className="text-xs text-slate-500">Smart Chinese · HSK 1–9</div></div>
      </Link>
      <nav aria-label="Các khu vực" className="flex gap-4 overflow-x-auto pb-2 md:block md:space-y-4 md:overflow-visible md:pb-0">
        {groups.map(group=>(
          <section key={group.label} className="min-w-max md:min-w-0">
            <p className="px-2 text-[11px] uppercase tracking-wider font-semibold text-slate-400 mb-1.5">{group.label}</p>
            <div className="flex gap-1 md:grid md:grid-cols-1">
              {group.items.map(({href,label,icon:Icon})=>{
                const active=href==="/" ? pathname==="/" : pathname===href||pathname.startsWith(href+"/");
                return <Link key={href} href={href} aria-current={active?"page":undefined} className={"flex shrink-0 gap-2.5 items-center rounded-xl px-3 py-2 text-sm transition-colors whitespace-nowrap "+(active?"bg-emerald-50 text-emerald-900 font-semibold ring-1 ring-emerald-100":"text-slate-600 hover:bg-slate-50 hover:text-emerald-800")}>
                  <Icon size={17} aria-hidden="true"/><span>{label}</span>
                </Link>;
              })}
            </div>
          </section>
        ))}
      </nav>
      <div className="hidden md:block mt-7 border-t pt-4 text-xs text-slate-400">Learn · Practice · Review · Progress</div>
    </aside>
  );
}
