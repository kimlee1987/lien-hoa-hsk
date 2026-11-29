"use client";

import { useEffect, useRef, useState } from "react";

type QuizResult = { totalMistakes: number };
type WriterInstance = {
  animateCharacter: () => void;
  animateStroke: (strokeNum: number) => void;
  quiz: (options: { onComplete?: (result: QuizResult) => void }) => void;
  cancelQuiz?: () => void;
};
type WriterFactory = { create: (element: HTMLElement, character: string, options: Record<string, unknown>) => WriterInstance };

export default function HanziStrokeAnimation({ character, onQuizComplete }: { character: string; onQuizComplete?: (mistakes: number) => void }) {
  const targetRef = useRef<HTMLDivElement>(null);
  const writerRef = useRef<WriterInstance | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [quizResult, setQuizResult] = useState<string>("");
  const [strokeNumber, setStrokeNumber] = useState(1);
  const [strokeCount, setStrokeCount] = useState(0);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError("");
    setQuizResult("");
    setStrokeNumber(1);\n    setStrokeCount(0);
    const element = targetRef.current;
    if (!element) return;
    element.replaceChildren();
    import("hanzi-writer").then((module) => {
      if (cancelled || !targetRef.current) return;
      const factory = module.default as unknown as WriterFactory;
      const writer = factory.create(element, character, {
        width: 240,
        height: 240,
        padding: 14,
        showOutline: true,
        showCharacter: false,
        strokeAnimationSpeed: 1,
        delayBetweenStrokes: 500,
        drawingWidth: 12,
        drawingColor: "#2563eb",
        radicalColor: "#16a34a",
        charDataLoader: (char: string, onComplete: (data: unknown) => void, onError: (error: Error) => void) => {
          fetch(`https://cdn.jsdelivr.net/npm/hanzi-writer-data@2.0.1/${encodeURIComponent(char)}.json`)
            .then((response) => {
              if (!response.ok) throw new Error("Chưa có dữ liệu thứ tự nét cho chữ này.");
              return response.json();
            })
            .then((data: unknown) => {
              const strokeData = data as { strokes?: unknown[] };
              setStrokeCount(Array.isArray(strokeData.strokes) ? strokeData.strokes.length : 0);
              onComplete(data);
              setLoading(false);
            })
            .catch((reason: Error) => { setError(reason.message || "Không tải được dữ liệu nét."); setLoading(false); onError(reason); });
        },
      });
      writerRef.current = writer;
      writer.animateCharacter();
    }).catch(() => {
      if (!cancelled) {
        setError("Không tải được bộ hoạt ảnh. Hãy kiểm tra kết nối rồi thử lại.");
        setLoading(false);
      }
    });
    return () => {
      cancelled = true;
      writerRef.current?.cancelQuiz?.();
      writerRef.current = null;
      element.replaceChildren();
    };
  }, [character]);

  return (
    <section className="rounded-2xl border bg-white p-4">
      <div className="flex items-center justify-between gap-2 flex-wrap">
        <h3 className="font-semibold">Thứ tự nét chuẩn · 笔顺</h3>
        <span className="text-xs text-slate-500">Nguồn dữ liệu: Make Me a Hanzi / Arphic</span>
      </div>
      <div className="mx-auto mt-3 max-w-[260px] aspect-square relative bg-slate-50 rounded-xl border overflow-hidden">
        <div ref={targetRef} className="w-full h-full" />
        {loading && <div className="absolute inset-0 grid place-items-center text-sm text-slate-500">Đang tải dữ liệu nét…</div>}
        {error && <div className="absolute inset-0 grid place-items-center p-4 text-sm text-amber-800 bg-amber-50">{error}</div>}
      </div>
      <div className="flex flex-wrap gap-2 mt-3">
        <button type="button" disabled={loading || !!error} onClick={() => writerRef.current?.animateCharacter()} className="px-3 py-2 rounded-lg bg-blue-700 text-white text-sm disabled:opacity-50">Phát lại tất cả nét</button>
        <button type="button" disabled={loading || !!error} onClick={() => writerRef.current?.animateStroke(strokeNumber - 1)} className="px-3 py-2 rounded-lg border text-sm disabled:opacity-50">Phát nét {strokeNumber}</button>
        <button type="button" disabled={loading || !!error} onClick={() => setStrokeNumber((n) => n >= (strokeCount || 20) ? 1 : n + 1)} className="px-3 py-2 rounded-lg border text-sm disabled:opacity-50">Nét kế / {strokeCount || "?"}</button>
        <button type="button" disabled={loading || !!error} onClick={() => { setQuizResult(""); writerRef.current?.quiz({ onComplete: (result) => { setQuizResult(`Hoàn thành! Số lỗi ghi nhận: ${result.totalMistakes}`); onQuizComplete?.(result.totalMistakes); } }); }} className="px-3 py-2 rounded-lg bg-emerald-700 text-white text-sm disabled:opacity-50">Luyện theo thứ tự nét</button>
      </div>
      {quizResult && <p role="status" className="mt-2 text-sm text-emerald-700">{quizResult}</p>}
      <p className="mt-3 text-xs text-slate-500">Dữ liệu nét tải từ CDN bên thứ ba khi cần. Chữ được gửi trong URL yêu cầu dữ liệu để CDN phục vụ đúng file; không gửi tài khoản hay tiến độ luyện.</p>
    </section>
  );
}
