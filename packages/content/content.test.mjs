import assert from "node:assert/strict";
import { test } from "node:test";
import { content } from "./build.mjs";

test("every help article has a known topic, a unique id and an answer", () => {
  const topics = new Set(content.helpTopics.map((t) => t.id));
  assert.equal(new Set(content.help.map((h) => h.id)).size, content.help.length);
  for (const h of content.help) {
    assert.ok(topics.has(h.topic), `${h.id}: topic ${h.topic}`);
    assert.ok(h.answer.join(" ").length > 40, `${h.id}: too short to help`);
    assert.match(h.id, /^[a-z0-9-]+$/);
  }
  for (const t of topics) assert.ok(content.help.some((h) => h.topic === t), `${t} has no articles`);
});

test("text is finished and in plain words", () => {
  const all = JSON.stringify(content);
  for (const bad of [/lorem/i, /\bTODO\b/, /\bTBD\b/, /—/, /  /]) assert.doesNotMatch(all, bad);
});

test("the organizer checklist runs from first to last", () => {
  const days = content.checklist.map((c) => c.daysBefore);
  assert.deepEqual(days, [...days].sort((a, b) => b - a));
  assert.equal(new Set(content.checklist.map((c) => c.id)).size, content.checklist.length);
});
