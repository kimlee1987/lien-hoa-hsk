export type GrammarExample = { zh: string; pinyin: string; vi: string };
export type GrammarPoint = {
  id: string;
  title: string;
  level: number;
  pattern: string;
  meaning: string;
  examples: GrammarExample[];
};
export function normalizeGrammarRows(rows: unknown): GrammarPoint[];
