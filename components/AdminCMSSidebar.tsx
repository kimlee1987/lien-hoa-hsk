"use client";
import Link from "next/link";
import {usePathname} from "next/navigation";
import {LayoutDashboard,Layers3,ShieldCheck,FileText,ChevronRight} from "lucide-react";

const links=[
  {href:"/admin",label:"CMS Overview",icon:LayoutDashboard},
  {href:"/admin/courses",label:"Khóa học & bài học",icon:Layers3},
  {href:"/admin/content",label:"Từ vựng & ngữ pháp",icon:FileText},
  {href:"/admin/setup",label:"Thiết lập quyền",icon:ShieldCheck}
];

export default function AdminCMSSidebar(){
  const pathname=usePathname();
  return (
    <aside aria-label="Điều hướng CMS" className="w-full md:w-64 md:shrink-0 bg-slate-950 text-white p-3 sm:p-4 md:p-5 md:min-h-screen md:sticky md:top-0 md:self-start">
      <Link href="/admin" className="flex items-center gap-3 mb-3 md:mb-7">
        <div className="w-10 h-10 rounded-xl bg-blue-500/15 border border-blue-400/20 grid place-items-center text-blue-300 font-bold">LH</div>
        <div><p className="font-bold text-lg tracking-tight">LIÊN HOA HSK</p><p className="text-[10px] uppercase tracking-[.18em] text-blue-300 mt-1">Content Admin · CMS</p></div>
      </Link>
      <div className="hidden md:block rounded-xl bg-white/5 border border-white/10 p-3 mb-5">
        <p className="text-xs text-slate-300">CONTENT WORKSPACE</p>
        <p className="text-[11px] text-slate-500 mt-1">Learning content management</p>
      </div>
      <nav aria-label="Các khu vực CMS" className="flex gap-2 overflow-x-auto pb-2 md:block md:space-y-1 md:overflow-visible md:pb-0">
        {links.map(({href,label,icon:Icon})=>{
          const active=pathname===href||pathname.startsWith(href+"/");
          return <Link key={href} href={href} aria-current={active?"page":undefined} className={"flex shrink-0 items-center gap-3 rounded-xl px-3 py-2.5 text-sm whitespace-nowrap transition "+(active?"bg-blue-500/15 text-blue-200 ring-1 ring-blue-400/20":"text-slate-400 hover:bg-white/5 hover:text-white")}>
            <Icon size={17} aria-hidden="true"/><span className="flex-1">{label}</span>{active&&<ChevronRight size={15}/>}
          </Link>;
        })}
      </nav>
      <div className="flex gap-2 mt-3 md:mt-7 md:block">
        <Link href="/" className="block shrink-0 border border-slate-800 rounded-xl px-3 py-2.5 text-xs sm:text-sm text-slate-400 hover:bg-slate-800 hover:text-white">↗ Learner Portal</Link>
        <Link href="/superadmin" className="block shrink-0 border border-slate-800 rounded-xl px-3 py-2.5 text-xs sm:text-sm text-slate-400 hover:bg-slate-800 hover:text-white md:mt-2">↗ Super Admin Portal</Link>
      </div>
    </aside>
  );
}
