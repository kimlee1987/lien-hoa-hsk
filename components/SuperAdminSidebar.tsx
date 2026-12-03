"use client";
import Link from "next/link";
import {usePathname} from "next/navigation";
import {LayoutDashboard,Users,BookOpen,Languages,GraduationCap,ClipboardCheck,ShieldCheck,Settings,Activity,FileText,ChevronRight} from "lucide-react";

const items=[
  {href:"/superadmin",label:"Dashboard",icon:LayoutDashboard},
  {href:"/superadmin/users",label:"User & Roles",icon:Users},
  {href:"/admin/courses",label:"Courses CMS",icon:BookOpen},
  {href:"/admin/content",label:"Vocabulary & Grammar",icon:Languages},
  {href:"/superadmin/curriculum",label:"HSK Curriculum",icon:GraduationCap},
  {href:"/superadmin/exams",label:"Exam CMS",icon:ClipboardCheck},
  {href:"/superadmin/security",label:"Security & Access",icon:ShieldCheck},
  {href:"/superadmin/settings",label:"System Settings",icon:Settings},
  {href:"/superadmin/audit",label:"Audit & Activity",icon:Activity},
  {href:"/admin/setup",label:"Admin Setup SQL",icon:FileText}
];

export default function SuperAdminSidebar(){
  const pathname=usePathname();
  return (
    <aside aria-label="Điều hướng Super Admin" className="w-full lg:w-64 lg:shrink-0 bg-slate-950 text-white p-3 sm:p-4 lg:p-5 lg:min-h-screen lg:sticky lg:top-0 lg:self-start">
      <Link href="/superadmin" className="flex items-center gap-3 mb-3 lg:mb-7">
        <div className="w-10 h-10 rounded-xl bg-emerald-500/15 border border-emerald-400/20 grid place-items-center text-emerald-300 font-bold">LH</div>
        <div><div className="font-bold text-lg tracking-tight">LIÊN HOA HSK</div><div className="text-[10px] uppercase tracking-[.18em] text-emerald-300 mt-1">Super Admin</div></div>
      </Link>
      <div className="hidden lg:block rounded-xl bg-white/5 border border-white/10 p-3 mb-5">
        <div className="flex items-center gap-2 text-xs text-slate-300"><span className="w-2 h-2 rounded-full bg-emerald-400"/><span>Admin workspace</span></div>
        <p className="text-[11px] text-slate-500 mt-1">Management & control</p>
      </div>
      <nav aria-label="Các khu vực quản trị" className="flex gap-2 overflow-x-auto pb-2 lg:block lg:space-y-1 lg:overflow-visible lg:pb-0">
        {items.map(({href,label,icon:Icon})=>{
          const active=href==="/superadmin"?pathname===href:pathname===href||pathname.startsWith(href+"/");
          return <Link key={href} href={href} aria-current={active?"page":undefined} className={"flex shrink-0 gap-3 items-center rounded-xl px-3 py-2.5 text-sm whitespace-nowrap transition "+(active?"bg-emerald-500/15 text-emerald-200 ring-1 ring-emerald-400/20":"text-slate-400 hover:bg-white/5 hover:text-white")}>
            <Icon size={17} aria-hidden="true"/><span className="flex-1">{label}</span>{active&&<ChevronRight size={15}/>}
          </Link>;
        })}
      </nav>
      <div className="mt-3 lg:mt-7 lg:pt-5 lg:border-t lg:border-slate-800">
        <Link href="/" className="inline-block rounded-xl border border-slate-800 px-3 py-2.5 text-xs sm:text-sm text-slate-400 hover:bg-slate-800 hover:text-white">↗ Learner Portal</Link>
        <p className="hidden lg:block text-[10px] text-slate-600 px-3 pt-4">Liên Hoa HSK · Admin Console</p>
      </div>
    </aside>
  );
}
