"use client";
import { useMemo, useState } from "react";
import Sidebar from "@/components/Sidebar";
const words = [
 {hanzi:"你好",pinyin:"nǐ hǎo",meaning:"xin chào",example:"你好！",translation:"Xin chào!"},
 {hanzi:"我",pinyin:"wǒ",meaning:"tôi, mình",example:"我是学生。",translation:"Tôi là học sinh."},
 {hanzi:"你",pinyin:"nǐ",meaning:"bạn",example:"你好吗？",translation:"Bạn khỏe không?"},
 {hanzi:"他",pinyin:"tā",meaning:"anh ấy",example:"他是老师。",translation:"Anh ấy là giáo viên."},
 {hanzi:"她",pinyin:"tā",meaning:"cô ấy",example:"她是学生。",translation:"Cô ấy là học sinh."},
 {hanzi:"是",pinyin:"shì",meaning:"là",example:"我是中国人。",translation:"Tôi là người Trung Quốc."},
 {hanzi:"不",pinyin:"bù",meaning:"không",example:"我不去。",translation:"Tôi không đi."},
 {hanzi:"有",pinyin:"yǒu",meaning:"có",example:"我有书。",translation:"Tôi có sách."},
 {hanzi:"好",pinyin:"hǎo",meaning:"tốt, khỏe",example:"很好。",translation:"Rất tốt."},
 {hanzi:"人",pinyin:"rén",meaning:"người",example:"三个人。",translation:"Ba người."},
 {hanzi:"学生",pinyin:"xuésheng",meaning:"học sinh, sinh viên",example:"我是学生。",translation:"Tôi là sinh viên."},
 {hanzi:"老师",pinyin:"lǎoshī",meaning:"giáo viên",example:"老师好！",translation:"Em chào thầy/cô!"},
 {hanzi:"中国",pinyin:"Zhōngguó",meaning:"Trung Quốc",example:"我去中国。",translation:"Tôi đi Trung Quốc."},
 {hanzi:"中国人",pinyin:"Zhōngguó rén",meaning:"người Trung Quốc",example:"他是中国人。",translation:"Anh ấy là người Trung Quốc."},
 {hanzi:"吗",pinyin:"ma",meaning:"trợ từ nghi vấn",example:"你好吗？",translation:"Bạn khỏe không?"},
 {hanzi:"呢",pinyin:"ne",meaning:"trợ từ hỏi/nhấn tiếp",example:"你呢？",translation:"Còn bạn thì sao?"},
 {hanzi:"谢谢",pinyin:"xièxie",meaning:"cảm ơn",example:"谢谢你。",translation:"Cảm ơn bạn."},
 {hanzi:"再见",pinyin:"zàijiàn",meaning:"tạm biệt",example:"明天再见。",translation:"Ngày mai gặp lại."},
 {hanzi:"请",pinyin:"qǐng",meaning:"mời, xin vui lòng",example:"请坐。",translation:"Mời ngồi."},
 {hanzi:"书",pinyin:"shū",meaning:"sách",example:"这是书。",translation:"Đây là sách."},
];
export default function Vocabulary(){
 const [query,setQuery]=useState("");
 const filtered=useMemo(()=>words.filter(w=>[w.hanzi,w.pinyin,w.meaning,w.example,w.translation].join(" ").toLowerCase().includes(query.trim().toLowerCase())),[query]);
 return <div className="md:flex min-h-screen"><Sidebar/><main className="p-5 md:p-8 flex-1 max-w-6xl">
 <header className="mb-6"><p className="text-blue-700 font-semibold">HỌC TỪ VỰNG</p><h1 className="text-3xl font-bold mt-1">Kho từ vựng</h1><p className="text-slate-500 mt-2">Tra chữ Hán, pinyin, nghĩa tiếng Việt và ví dụ. Bộ từ dưới đây là nội dung mẫu khởi đầu, sẽ được mở rộng theo giáo trình.</p></header>
 <input className="border rounded-xl p-3 w-full sm:max-w-xl mb-5" placeholder="Tìm chữ Hán, pinyin hoặc nghĩa…" value={query} onChange={e=>setQuery(e.target.value)}/>
 <div className="text-sm text-slate-500 mb-3">Hiển thị {filtered.length}/{words.length} từ mẫu HSK 1</div>
 <div className="grid md:grid-cols-2 xl:grid-cols-3 gap-3">{filtered.map(w=><article key={w.hanzi+w.pinyin} className="bg-white border rounded-2xl p-5 shadow-sm"><div className="flex justify-between gap-2"><h2 className="text-3xl font-bold text-blue-700">{w.hanzi}</h2><span className="text-sm text-slate-500">{w.pinyin}</span></div><p className="font-medium mt-2">{w.meaning}</p><div className="border-t mt-4 pt-3"><p className="text-lg">{w.example}</p><p className="text-slate-500 text-sm">{w.translation}</p></div></article>)}</div>
 {filtered.length===0&&<div className="border rounded-xl p-8 text-center text-slate-500">Không tìm thấy từ phù hợp.</div>}
 </main></div>;
}