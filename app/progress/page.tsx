"use client";
import {useEffect,useState} from "react";
import Sidebar from "@/components/Sidebar";
const tasks=["Làm quen chữ Hán và pinyin","Học 20 từ vựng mẫu HSK 1","Ôn mẫu câu chào hỏi","Luyện nghe và đọc đoạn hội thoại"];
export default function ProgressPage(){
 const [done,setDone]=useState<boolean[]>([false,false,false,false]);
 useEffect(()=>{try{const raw=localStorage.getItem("lienhoa-hsk-progress-v1");if(raw){const parsed=JSON.parse(raw);if(Array.isArray(parsed)&&parsed.length===tasks.length)setDone(parsed)}}catch{}},[]);
 function toggle(index:number){const next=done.map((v,i)=>i===index?!v:v);setDone(next);try{localStorage.setItem("lienhoa-hsk-progress-v1",JSON.stringify(next))}catch{}}
 const percent=Math.round(done.filter(Boolean).length/tasks.length*100);
 return <div className="md:flex min-h-screen"><Sidebar/><main className="p-5 md:p-8 flex-1 max-w-4xl"><h1 className="text-3xl font-bold">Tiến độ học tập</h1><p className="text-slate-500 mt-2">Theo dõi các hoạt động mẫu của HSK 1 trên thiết bị này.</p><section className="bg-white border rounded-2xl p-5 mt-6"><div className="flex justify-between"><span className="font-semibold">HSK 1 · Bước khởi đầu</span><span>{percent}%</span></div><div className="h-3 rounded-full bg-slate-100 mt-3 overflow-hidden"><div className="h-full bg-blue-600 transition-all" style={{width:percent+"%"}}/></div><p className="text-sm text-slate-500 mt-2">{done.filter(Boolean).length}/{tasks.length} hoạt động hoàn thành</p></section><div className="space-y-3 mt-5">{tasks.map((task,i)=><label key={task} className="flex gap-3 items-center border bg-white rounded-xl p-4 cursor-pointer"><input type="checkbox" checked={done[i]} onChange={()=>toggle(i)} className="w-5 h-5"/><span className={done[i]?"line-through text-slate-400":"font-medium"}>{task}</span></label>)}</div><p className="text-xs text-slate-500 mt-5">Lưu ý: tiến độ hiện lưu trên trình duyệt này, chưa đồng bộ lên tài khoản Supabase.</p></main></div>
}