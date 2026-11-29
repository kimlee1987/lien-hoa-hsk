"use client";
import Link from "next/link";
import { BookOpen, LayoutDashboard, Layers3, Languages, ClipboardCheck, Bot, Shield, LogIn, GraduationCap, BrainCircuit, Pencil } from "lucide-react";
const nav = [
  {href:"/",label:"Tổng quan",icon:LayoutDashboard},
  {href:"/levels",label:"Lộ trình HSK 1–9",icon:Layers3},
  {href:"/vocabulary",label:"Từ vựng",icon:Languages},
  {href:"/grammar",label:"Ngữ pháp",icon:GraduationCap},
  {href:"/quiz",label:"Trắc nghiệm từ vựng",icon:BrainCircuit},
  {href:"/writing",label:"Luyện viết chữ Hán",icon:Pencil},
  {href:"/skills",label:"4 kỹ năng",icon:BookOpen},
  {href:"/mock-exams",label:"Thi thử",icon:ClipboardCheck},
  {href:"/ai-tutor",label:"AI Tutor",icon:Bot},
  {href:"/admin",label:"Quản trị CMS",icon:Shield},
];
export default function Sidebar(){
 return <aside className="w-full md:w-64 bg-white border-r border-slate-200 p-5 md:min-h-screen">
  <div className="font-bold text-xl text-blue-800 mb-1">LIÊN HOA HSK</div><div className="text-xs text-slate-500 mb-6">Chinese learning · HSK 1–9</div>
  <nav className="space-y-1">{nav.map(({href,label,icon:Icon})=><Link key={href} href={href} className="flex gap-3 items-center rounded-xl px-3 py-2.5 text-slate-600 hover:bg-blue-50 hover:text-blue-700"><Icon size={18}/>{label}</Link>)}<Link href="/account" className="flex gap-3 items-center rounded-xl px-3 py-2.5 mt-3 border border-blue-100 text-blue-700 hover:bg-blue-50"><LogIn size={18}/>Đăng nhập / Đăng ký</Link></nav>
 </aside>;
}