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

test("lists people pick from have no repeats and nothing empty", () => {
  const { quickReplies, headlineIdeas, aboutPrompts, postIdeas, dailyTips, starters, conversationCards } = content;
  for (const list of [quickReplies, headlineIdeas, aboutPrompts, postIdeas, dailyTips, ...Object.values(starters), Object.values(conversationCards).flat()]) {
    assert.equal(new Set(list).size, list.length, `repeated: ${list.find((x, i) => list.indexOf(x) !== i)}`);
    assert.ok(list.every((x) => x.trim() === x && x.length > 3));
  }
});

test("packing lists and manners cover every kind of event", () => {
  const slugs = content.categoryGuides.map((g) => g.slug);
  assert.deepEqual(content.packingLists.map((p) => p.slug), slugs);
  assert.deepEqual(content.etiquette.map((p) => p.slug), slugs);
});

test("run sheets go forward in time and each step has a time", () => {
  for (const r of content.runSheets) {
    assert.equal(r.minutes.length, r.steps.length, r.id);
    assert.deepEqual(r.minutes, [...r.minutes].sort((a, b) => a - b), r.id);
    assert.ok(r.minutes[0] < 0 && r.minutes.includes(0), `${r.id} has time to set up and a start`);
  }
});

test("ids and names that pages are looked up by are unique", () => {
  for (const [name, key] of [["guides", "id"], ["whatIf", "id"], ["cityGuides", "slug"], ["glossary", "term"], ["organizerGuides", "id"], ["teamRoles", "id"], ["letters", "id"], ["descriptions", "name"], ["announcements", "name"], ["replyTemplates", "name"]])
    assert.equal(new Set(content[name].map((x) => x[key])).size, content[name].length, name);
});

test("polls have two to six answers", () => {
  for (const p of content.pollIdeas) assert.ok(p.options.length >= 2 && p.options.length <= 6 && new Set(p.options).size === p.options.length, p.question);
});
