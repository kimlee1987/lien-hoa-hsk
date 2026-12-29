/**
 * Normalize published grammar rows into the learner-facing view model.
 * Kept dependency-free so the transformation can be exercised with Node's
 * built-in test runner without connecting to Supabase.
 *
 * @param {unknown} rows
 * @returns {Array<{id: string, title: string, level: number, pattern: string, meaning: string, examples: Array<{zh: string, pinyin: string, vi: string}>}>}
 */
export function normalizeGrammarRows(rows) {
  if (!Array.isArray(rows)) return [];

  return rows.map((row) => {
    const parsedLevel = Number(row?.hsk_level ?? 0);

    return {
      id: String(row?.id ?? ""),
      title: String(row?.title ?? ""),
      level: Number.isFinite(parsedLevel) ? parsedLevel : 0,
      pattern: String(row?.pattern ?? ""),
      meaning: String(row?.explanation_vi ?? ""),
      examples: (Array.isArray(row?.examples) ? row.examples : []).map((example) => ({
        zh: String(example?.zh ?? ""),
        pinyin: String(example?.pinyin ?? ""),
        vi: String(example?.vi ?? ""),
      })),
    };
  });
}
