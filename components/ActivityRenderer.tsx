"use client";

import { useMemo, useState } from "react";

export type LessonActivity = {
  id: string;
  activity_type: string;
  title: string;
  instructions_vi: string | null;
  content: Record<string, unknown>;
  sort_order: number;
};

type Flashcard = {
  hanzi?: string;
  pinyin?: string;
  meaning_vi?: string;
  example_zh?: string;
  example_pinyin?: string;
  example_vi?: string;
};

function Flashcards({ items }: { items: Flashcard[] }) {
  const [index, setIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const current = items[index];
  if (!current) return <p className="text-sm text-slate-500">Hoạt động chưa có thẻ.</p>;
  const go = (next: number) => {
    setIndex(next);
    setFlipped(false);
  };
  return (
    <div className="mt-3">
      <div className="flex justify-between text-xs text-slate-500 mb-2" aria-live="polite">
        <span>Thẻ {index + 1}/{items.length}</span>
        <span>{flipped ? "Mặt ví dụ" : "Mặt từ vựng"}</span>
      </div>
      <button
        type="button"
        onClick={() => setFlipped((value) => !value)}
        aria-label={flipped ? "Hiện mặt từ vựng" : "Lật thẻ xem ví dụ"}
        className="w-full min-h-64 sm:min-h-72 rounded-2xl border border-emerald-200 bg-gradient-to-br from-white to-emerald-50 p-6 sm:p-8 text-center shadow-sm hover:shadow-md transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-emerald-700"
      >
        {flipped ? (
          <div className="space-y-3">
            <p className="text-3xl font-semibold text-slate-900">{current.example_zh || "—"}</p>
            {current.example_pinyin && <p className="text-emerald-700">{current.example_pinyin}</p>}
            {current.example_vi && <p className="text-slate-600">{current.example_vi}</p>}
            <span className="inline-block text-xs text-slate-400 pt-2">Nhấn để quay lại từ vựng</span>
          </div>
        ) : (
          <div className="space-y-3">
            <p className="text-5xl sm:text-6xl font-semibold text-slate-900">{current.hanzi || "—"}</p>
            {current.pinyin && <p className="text-lg text-emerald-700">{current.pinyin}</p>}
            {current.meaning_vi && <p className="text-lg text-slate-600">{current.meaning_vi}</p>}
            <span className="inline-block text-xs text-slate-400 pt-2">Nhấn để xem ví dụ</span>
          </div>
        )}
      </button>
      <div className="grid grid-cols-3 gap-2 mt-3">
        <button type="button" onClick={() => go(Math.max(0, index - 1))} disabled={index === 0} className="rounded-xl border px-3 py-2 text-sm disabled:opacity-40">Trước</button>
        <button type="button" onClick={() => setFlipped((value) => !value)} className="rounded-xl bg-emerald-700 text-white px-3 py-2 text-sm">Lật thẻ</button>
        <button type="button" onClick={() => go(Math.min(items.length - 1, index + 1))} disabled={index === items.length - 1} className="rounded-xl border px-3 py-2 text-sm disabled:opacity-40">Tiếp</button>
      </div>
    </div>
  );
}

function Quiz({ items }: { items: Record<string, unknown>[] }) {
  const [answers, setAnswers] = useState<Record<number, number>>({});
  const [submitted, setSubmitted] = useState(false);
  const valid = items.filter((item) => Array.isArray(item.options) && Number.isInteger(item.answer_index));
  const score = valid.reduce((sum, item, i) => sum + (answers[i] === item.answer_index ? 1 : 0), 0);
  return (
    <div className="mt-3 space-y-4">
      {valid.map((item, i) => (
        <fieldset key={i} className="rounded-xl border p-4">
          <legend className="font-medium">{i + 1}. {String(item.question || "Câu hỏi")}</legend>
          <div className="mt-3 space-y-2">
            {(item.options as string[]).map((option, j) => (
              <label key={j} className="flex gap-2 items-start rounded-lg bg-slate-50 p-3 text-sm cursor-pointer">
                <input type="radio" name={`activity-quiz-${i}`} checked={answers[i] === j} disabled={submitted} onChange={() => setAnswers((old) => ({ ...old, [i]: j }))} className="mt-0.5" />
                <span>{option}</span>
              </label>
            ))}
          </div>
          {submitted && <p className="text-sm mt-2 text-emerald-700">Đáp án: {String((item.options as string[])[Number(item.answer_index)] ?? "")}</p>}
        </fieldset>
      ))}
      {!submitted ? <button type="button" onClick={() => setSubmitted(true)} disabled={valid.length === 0 || valid.some((_, i) => answers[i] === undefined)} className="rounded-xl bg-emerald-700 text-white px-4 py-2.5 disabled:opacity-40">Kiểm tra đáp án</button> : <div className="rounded-xl bg-emerald-50 p-4 text-emerald-800">Kết quả: {score}/{valid.length}<button type="button" onClick={() => { setAnswers({}); setSubmitted(false); }} className="ml-3 underline">Làm lại</button></div>}
    </div>
  );
}

export default function ActivityRenderer({ activity }: { activity: LessonActivity }) {
  const content = activity.content || {};
  const items = useMemo(() => Array.isArray(content.items) ? content.items as Record<string, unknown>[] : [], [content]);
  return (
    <article className="border bg-white rounded-2xl p-4 sm:p-5">
      <header>
        <p className="text-xs font-semibold tracking-wider text-emerald-700 uppercase">{activity.activity_type}</p>
        <h3 className="font-semibold text-lg mt-1">{activity.title}</h3>
        {activity.instructions_vi && <p className="text-sm text-slate-500 mt-2">{activity.instructions_vi}</p>}
      </header>
      {activity.activity_type === "flashcards" && <Flashcards items={items as Flashcard[]} />}
      {activity.activity_type === "quiz" && <Quiz items={items} />}
      {activity.activity_type === "reading" && (
        <div className="mt-3 rounded-xl bg-slate-50 p-4 space-y-2">
          {typeof content.text_zh === "string" && <p className="text-2xl leading-relaxed">{content.text_zh}</p>}
          {typeof content.text_pinyin === "string" && <p className="text-emerald-700">{content.text_pinyin}</p>}
          {typeof content.text_vi === "string" && <p className="text-slate-600">{content.text_vi}</p>}
        </div>
      )}
      {activity.activity_type === "speaking" && Array.isArray(content.prompts_vi) && (
        <ul className="mt-3 space-y-2 list-disc pl-5 text-sm">{(content.prompts_vi as string[]).map((prompt, i) => <li key={i}>{prompt}</li>)}</ul>
      )}
      {activity.activity_type === "writing" && Array.isArray(content.sentences) && (
        <div className="mt-3 space-y-2">{(content.sentences as string[]).map((sentence, i) => <p key={i} className="rounded-lg bg-slate-50 p-3 text-xl">{sentence}</p>)}</div>
      )}
      {activity.activity_type === "matching" && Array.isArray(content.pairs) && (
        <div className="mt-3 grid sm:grid-cols-2 gap-2">{(content.pairs as {zh?: string;vi?: string}[]).map((pair, i) => <div key={i} className="rounded-lg border p-3 flex justify-between gap-3"><span>{pair.zh}</span><span className="text-slate-500">{pair.vi}</span></div>)}</div>
      )}
    </article>
  );
}
