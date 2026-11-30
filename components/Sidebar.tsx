"use client";
import Link from "next/link";
import { BookOpen, LayoutDashboard, Layers3, Languages, ClipboardCheck, Bot, Shield, GraduationCap, BrainCircuit, Pencil, Headphones, Mic2, BookText, ChartNoAxesCombined, RotateCcw, UserRound } from "lucide-react";
const groups=[
 {label:"Tổng quan",items:[{href:"/",label:"Dashboard",icon:LayoutDashboard}]},
 {label:"Học tập",items:[{href:"/roadmap",label:"Lộ trình HSK 1–9",icon:Layers3},{href:"/lessons",label:"Thư viện bài học",icon:BookOpen},{href:"/vocabulary",label:"Từ vựng",icon:Languages},{href:"/grammar",label:"Ngữ pháp",icon:GraduationCap},{href:"/writing",label:"Luyện viết chữ Hán",icon:Pencil}]},
 {label:"Kỹ năng",items:[{href:"/skills",label:"Trung tâm 4 kỹ năng",icon:BookOpen},{href:"/listening",label:"Luyện nghe",icon:Headphones},{href:"/speaking",label:"Luyện nói",icon:Mic2},{href:"/reading",label:"Luyện đọc",icon:BookText}]},
 {label:"Luyện tập",items:[{href:"/quiz",label:"Trắc nghiệm",icon:BrainCircuit},{href:"/mock-exams",label:"Thi thử",icon:ClipboardCheck},{href:"/smart-review",label:"Ôn tập thông minh",icon:RotateCcw},{href:"/progress",label:"Tiến độ",icon:ChartNoAxesCombined},{href:"/ai-tutor",label:"AI Tutor",icon:Bot}]},
 {label:"Tài khoản",items:[{href:"/account",label:"Đăng nhập / tài khoản",icon:UserRound},{href:"/profile",label:"Hồ sơ học tập",icon:UserRound},{href:"/subscription",label:"Gói học",icon:GraduationCap},{href:"/admin",label:"Quản trị CMS",icon:Shield},{href:"/admin/courses",label:"Quản lý khóa học",icon:BookText},{href:"/admin/content",label:"Quản lý học liệu",icon:BookText},{href:"/admin/setup",label:"Thiết lập Admin",icon:Shield},{href:"/admin/users",label:"Quản lý người dùng",icon:UserRound}]}
];
export default function Sidebar(){
 return <aside className="w-full md:w-64 md:shrink-0 bg-white border-b md:border-b-0 md:border-r border-slate-200 p-4 md:p-5 md:min-h-screen">
  <Link href="/" className="block mb-5"><div className="font-bold text-xl text-emerald-800">LIÊN HOA HSK</div><div className="text-xs text-slate-500 mt-1">Smart Chinese Learning · 1–9</div></Link>
  <nav className="space-y-4">{groups.map(group=><section key={group.label}><p className="px-2 text-[11px] uppercase tracking-wider font-semibold text-slate-400 mb-1.5">{group.label}</p><div className="grid grid-cols-2 md:grid-cols-1 gap-1">{group.items.map(({href,label,icon:Icon})=><Link key={href} href={href} className="flex gap-2.5 items-center rounded-xl px-3 py-2 text-sm text-slate-600 hover:bg-emerald-50 hover:text-emerald-800 transition-colors"><Icon size={17}/><span>{label}</span></Link>)}</div></section>)}</nav>
 </aside>;
}
