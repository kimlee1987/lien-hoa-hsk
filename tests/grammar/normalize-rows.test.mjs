import test from "node:test";
import assert from "node:assert/strict";
import { normalizeGrammarRows } from "../../lib/grammar/normalize-rows.mjs";

test("normalizes a published grammar row for the learner view", () => {
  const result = normalizeGrammarRows([{
    id: 42,
    hsk_level: 3,
    title: "把字句",
    pattern: "主语 + 把 + 宾语 + 动词",
    explanation_vi: "Đưa tân ngữ lên trước động từ.",
    examples: [{ zh: "我把书放在桌子上。", pinyin: "Wǒ bǎ shū fàng zài zhuōzi shàng.", vi: "Tôi đặt sách lên bàn." }],
  }]);

  assert.deepEqual(result, [{
    id: "42",
    title: "把字句",
    level: 3,
    pattern: "主语 + 把 + 宾语 + 动词",
    meaning: "Đưa tân ngữ lên trước động từ.",
    examples: [{ zh: "我把书放在桌子上。", pinyin: "Wǒ bǎ shū fàng zài zhuōzi shàng.", vi: "Tôi đặt sách lên bàn." }],
  }]);
});

test("returns an empty list for an empty successful query", () => {
  assert.deepEqual(normalizeGrammarRows([]), []);
});

test("handles null result sets and null rows without throwing", () => {
  assert.deepEqual(normalizeGrammarRows(null), []);
  assert.deepEqual(normalizeGrammarRows([null, { id: "g-1", examples: [null, {}] }]), [
    {
      id: "",
      title: "",
      level: 0,
      pattern: "",
      meaning: "",
      examples: [],
    },
    {
      id: "g-1",
      title: "",
      level: 0,
      pattern: "",
      meaning: "",
      examples: [{ zh: "", pinyin: "", vi: "" }, { zh: "", pinyin: "", vi: "" }],
    },
  ]);
});

test("falls back to level zero for non-finite or malformed HSK levels", () => {
  const result = normalizeGrammarRows([
    { id: "bad-text", hsk_level: "not-a-number" },
    { id: "infinite", hsk_level: Infinity },
    { id: "valid-string", hsk_level: "4" },
  ]);

  assert.deepEqual(result.map(({ id, level }) => ({ id, level })), [
    { id: "bad-text", level: 0 },
    { id: "infinite", level: 0 },
    { id: "valid-string", level: 4 },
  ]);
});
