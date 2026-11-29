"use client";

import { useMemo, useState, useEffect } from "react";
import Sidebar from "@/components/Sidebar";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";

const demoWords = [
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

const STORAGE_KEY = "lienhoa-hsk-vocabulary-known-v1";

export default function Vocabulary() {
  const [query, setQuery] = useState("");
  const [studyMode, setStudyMode] = useState(false);
  const [revealed, setRevealed] = useState(false);
  const [cardIndex, setCardIndex] = useState(0);
  const [known, setKnown] = useState<string[]>([]);
  const [words, setWords] = useState(demoWords);
  const [dbLoaded, setDbLoaded] = useState(false);
  const [dataNotice, setDataNotice] = useState("");

  useEffect(() => {
    let active = true;
    async function loadPublishedVocabulary() {
      try {
        const supabase = createClient();
        const { data, error } = await supabase.from("vocabulary").select("hanzi,pinyin,meaning_vi,example_zh,example_vi,hsk_level").eq("is_published", true).order("hsk_level").order("hanzi").limit(3000);
        if (error) throw error;
        if (active && data && data.length) {
          setWords(data.map((row) => ({ hanzi: row.hanzi, pinyin: row.pinyin, meaning: row.meaning_vi, example: row.example_zh || "", translation: row.example_vi || "" })));
          setDataNotice("Đang hiển thị dữ liệu từ Supabase.");
        } else if (active) setDataNotice("Chưa có từ vựng xuất bản trong Supabase; đang dùng bộ mẫu.");
      } catch {
        if (active) setDataNotice("Không tải được dữ liệu Supabase; đang dùng bộ mẫu.");
      } finally {
        if (active) setDbLoaded(true);
      }
    }
    loadPublishedVocabulary();
    return () => { active = false; };
  }, []);

  useEffect(() => {
    try {
      const stored = localStorage.getItem(STORAGE_KEY);
      if (stored) {
        const parsed: unknown = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.every((item) => typeof item === "string")) {
          setKnown(parsed);
        }
      }
    } catch {
      // Ignore unavailable or malformed local storage.
    }
  }, []);

  const filtered = useMemo(
    () => words.filter((word) =>
      [word.hanzi, word.pinyin, word.meaning, word.example, word.translation]
        .join(" ")
        .toLowerCase()
        .includes(query.trim().toLowerCase()),
    ),
    [query, words],
  );

  function toggleKnown(hanzi: string) {
    const next = known.includes(hanzi) ? known.filter((item) => item !== hanzi) : [...known, hanzi];
    setKnown(next);
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
    } catch {
      // Keep state for this session if storage is unavailable.
    }
  }

  function nextCard() {
    setRevealed(false);
    setCardIndex((current) => (current + 1) % words.length);
  }

  const current = words[cardIndex];

  return (
    <div className="md:flex min-h-screen">
      <Sidebar />
      <main className="p-5 md:p-8 flex-1 max-w-6xl">
        <header className="mb-6">
          <p className="text-blue-700 font-semibold">HỌC TỪ VỰNG</p>
          <h1 className="text-3xl font-bold mt-1">Kho từ vựng</h1>
          <p className="text-slate-500 mt-2">Tra chữ Hán, pinyin, nghĩa tiếng Việt và ví dụ theo dữ liệu đã xuất bản.</p>
        </header>

        <section className="border bg-white rounded-2xl p-4 mb-5">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="font-semibold">Ôn tập flashcard</h2>
              <p className="text-sm text-slate-500">Đã đánh dấu nhớ {known.length}/{words.length} từ trên thiết bị này.</p>
            </div>
            <button onClick={() => { setStudyMode((value) => !value); setRevealed(false); }} className="rounded-xl bg-blue-700 text-white px-4 py-2 font-medium">
              {studyMode ? "Thoát ôn tập" : "Bắt đầu ôn tập"}
            </button>
          </div>
          <div className="h-2 bg-slate-100 rounded-full overflow-hidden mt-3">
            <div className="h-full bg-blue-600" style={{ width: `${Math.round(known.length / words.length * 100)}%` }} />
          </div>
        </section>

        {studyMode ? (
          <section className="max-w-xl mx-auto border rounded-2xl bg-white shadow-sm p-6 text-center">
            <p className="text-sm text-slate-500">Thẻ {cardIndex + 1}/{words.length}</p>
            <div className="min-h-56 flex flex-col justify-center">
              <h2 className="text-5xl font-bold text-blue-700">{current.hanzi}</h2>
              <p className="text-lg text-slate-500 mt-2">{current.pinyin}</p>
              {revealed && (
                <div className="mt-5 border-t pt-4">
                  <p className="text-xl font-semibold">{current.meaning}</p>
                  <p className="text-lg mt-3">{current.example}</p>
                  <p className="text-sm text-slate-500">{current.translation}</p>
                </div>
              )}
            </div>
            {!revealed ? (
              <button onClick={() => setRevealed(true)} className="w-full rounded-xl border px-4 py-3 font-medium">Hiện nghĩa và ví dụ</button>
            ) : (
              <div className="grid sm:grid-cols-2 gap-2">
                <button onClick={() => toggleKnown(current.hanzi)} className="rounded-xl bg-emerald-600 text-white px-4 py-3 font-medium">
                  {known.includes(current.hanzi) ? "Bỏ đánh dấu đã nhớ" : "Đã nhớ từ này"}
                </button>
                <button onClick={nextCard} className="rounded-xl bg-blue-700 text-white px-4 py-3 font-medium">Từ tiếp theo</button>
              </div>
            )}
          </section>
        ) : (
          <>
            {dataNotice && <p className="text-sm text-slate-500 mb-2" role="status">{dataNotice}</p>}\n            <input className="border rounded-xl p-3 w-full sm:max-w-xl mb-5" placeholder="Tìm chữ Hán, pinyin hoặc nghĩa…" value={query} onChange={(event) => setQuery(event.target.value)} />
            <div className="text-sm text-slate-500 mb-3">Hiển thị {filtered.length}/{words.length} từ vựng đã tải {dbLoaded ? "" : "…"}</div>
            <div className="grid md:grid-cols-2 xl:grid-cols-3 gap-3">
              {filtered.map((word) => (
                <article key={word.hanzi + word.pinyin} className="bg-white border rounded-2xl p-5 shadow-sm">
                  <div className="flex justify-between gap-2"><h2 className="text-3xl font-bold text-blue-700">{word.hanzi}</h2><span className="text-sm text-slate-500">{word.pinyin}</span></div>
                  <p className="font-medium mt-2">{word.meaning}</p>
                  <div className="border-t mt-4 pt-3"><p className="text-lg">{word.example}</p><p className="text-slate-500 text-sm">{word.translation}</p></div>
                  <div className="flex flex-wrap gap-2 mt-3">{Array.from(word.hanzi).filter((glyph)=>/\p{Script=Han}/u.test(glyph)).map((glyph,index)=><Link key={`${glyph}-${index}`} href={`/writing?char=${encodeURIComponent(glyph)}`} className="rounded-lg border border-blue-200 bg-blue-50 px-3 py-2 text-sm text-blue-700">Luyện viết {glyph}</Link>)}</div><button onClick={() => toggleKnown(word.hanzi)} className={`mt-4 rounded-lg px-3 py-2 text-sm font-medium ${known.includes(word.hanzi) ? "bg-emerald-100 text-emerald-800" : "border text-slate-700"}`}>
                    {known.includes(word.hanzi) ? "✓ Đã nhớ" : "Đánh dấu đã nhớ"}
                  </button>
                </article>
              ))}
            </div>
            {filtered.length === 0 && <div className="border rounded-xl p-8 text-center text-slate-500">Không tìm thấy từ phù hợp.</div>}
          </>
        )}
      </main>
    </div>
  );
}
