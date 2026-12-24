import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment, type RulesTestEnvironment } from "@firebase/rules-unit-testing";
import {
  collection, deleteDoc, doc, getDoc, getDocs, limit, query, serverTimestamp, setDoc, Timestamp, updateDoc, where,
} from "firebase/firestore";
import { afterAll, beforeAll, beforeEach, expect, test } from "vitest";

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-bigshor",
    firestore: { rules: readFileSync("../firestore_rules/firestore.rules", "utf8") },
  });
});
afterAll(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const message = { senderId: "asha", kind: "text", text: "hi", createdAt: Timestamp.now() };
    await Promise.all([
      setDoc(doc(db, "conversations/open"), { memberIds: ["asha", "bilal"], open: true, lastMessageAt: Timestamp.now() }),
      setDoc(doc(db, "conversations/closed"), { memberIds: ["asha", "bilal"], open: false, lastMessageAt: Timestamp.now() }),
      setDoc(doc(db, "conversations/open/messages/m1"), message),
      setDoc(doc(db, "users/asha/notifications/n1"), { title: "Ticket ready", readAt: null }),
      setDoc(doc(db, "users/asha/blocked/carl"), { at: Timestamp.now() }),
      setDoc(doc(db, "posts/shown"), { authorId: "asha", status: "visible", audience: "everyone" }),
      setDoc(doc(db, "posts/hidden"), { authorId: "asha", status: "hidden", audience: "everyone" }),
      setDoc(doc(db, "posts/friends"), { authorId: "asha", status: "visible", audience: "friends" }),
      setDoc(doc(db, "posts/shown/comments/c1"), { authorId: "bilal", status: "visible", text: "nice" }),
      setDoc(doc(db, "posts/shown/comments/c2"), { authorId: "bilal", status: "hidden", text: "rude" }),
      setDoc(doc(db, "publicEvents/e1"), { title: "Meetup" }),
      setDoc(doc(db, "publicProfiles/asha"), { name: "Asha" }),
    ]);
  });
});

const as = (uid: string) => env.authenticatedContext(uid).firestore();
const visitor = () => env.unauthenticatedContext().firestore();
const text = (senderId: string, more: object = {}) => ({ senderId, kind: "text", text: "hello", createdAt: serverTimestamp(), ...more });

test("members read a conversation; strangers and visitors do not", async () => {
  for (const path of ["conversations/open", "conversations/open/messages/m1"]) {
    await assertSucceeds(getDoc(doc(as("bilal"), path)));
    await assertFails(getDoc(doc(as("carl"), path)));
    await assertFails(getDoc(doc(visitor(), path)));
  }
  const mine = await assertSucceeds(getDocs(query(collection(as("bilal"), "conversations"), where("memberIds", "array-contains", "bilal"))));
  expect(mine.size).toBe(2);
  await assertFails(getDocs(collection(as("bilal"), "conversations")));
});

test("messages load in pages of at most 100", async () => {
  const messages = collection(as("bilal"), "conversations/open/messages");
  await assertSucceeds(getDocs(query(messages, limit(100))));
  await assertFails(getDocs(query(messages, limit(101))));
});

test("a member sends text as themselves only", async () => {
  const send = (uid: string, data: object, conversation = "open") => setDoc(doc(collection(as(uid), `conversations/${conversation}/messages`)), data);
  await assertSucceeds(send("bilal", text("bilal")));
  await assertSucceeds(send("bilal", text("bilal", { replyTo: "m1" })));
  await assertFails(send("bilal", text("asha")));
  await assertFails(send("carl", text("carl")));
  await assertFails(send("bilal", text("bilal"), "closed"));
  for (const bad of [
    { text: "" }, { text: "   " }, { text: "x".repeat(2001) }, { text: 5 }, { kind: "image" }, { isAdmin: true },
    { createdAt: Timestamp.fromMillis(0) }, { replyTo: 7 },
  ]) await assertFails(send("bilal", text("bilal", bad)));
});

test("nobody edits or deletes messages, or changes who is in a conversation, from an app", async () => {
  await assertFails(updateDoc(doc(as("asha"), "conversations/open/messages/m1"), { text: "changed" }));
  await assertFails(deleteDoc(doc(as("asha"), "conversations/open/messages/m1")));
  await assertFails(updateDoc(doc(as("asha"), "conversations/open"), { memberIds: ["asha", "bilal", "carl"] }));
  await assertFails(setDoc(doc(as("asha"), "conversations/new"), { memberIds: ["asha", "carl"], open: true }));
});

test("typing and read marks are your own", async () => {
  for (const kind of ["typing", "reads"]) {
    await assertSucceeds(setDoc(doc(as("bilal"), `conversations/open/${kind}/bilal`), { at: serverTimestamp() }));
    await assertFails(setDoc(doc(as("bilal"), `conversations/open/${kind}/asha`), { at: serverTimestamp() }));
    await assertFails(setDoc(doc(as("carl"), `conversations/open/${kind}/carl`), { at: serverTimestamp() }));
  }
});

test("notifications are private and can only be marked read", async () => {
  await assertFails(getDoc(doc(as("bilal"), "users/asha/notifications/n1")));
  const mine = doc(as("asha"), "users/asha/notifications/n1");
  await assertSucceeds(getDoc(mine));
  await assertFails(updateDoc(mine, { title: "Free money", readAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(mine, { readAt: serverTimestamp() }));
  await assertFails(setDoc(doc(as("bilal"), "users/asha/notifications/n2"), { title: "spam" }));
});

test("posts follow audience, moderation and blocks", async () => {
  await assertSucceeds(getDoc(doc(as("bilal"), "posts/shown")));
  await assertFails(getDoc(doc(as("carl"), "posts/shown"))); // blocked by the author
  await assertFails(getDoc(doc(as("bilal"), "posts/hidden")));
  await assertFails(getDoc(doc(as("bilal"), "posts/friends")));
  await assertSucceeds(getDoc(doc(as("asha"), "posts/hidden")));
  await assertFails(setDoc(doc(as("bilal"), "posts/mine"), { authorId: "bilal", status: "visible", audience: "everyone" }));

  const visible = (uid: string) => query(collection(as(uid), "posts/shown/comments"), where("status", "==", "visible"), limit(50));
  expect((await assertSucceeds(getDocs(visible("bilal")))).size).toBe(1);
  await assertFails(getDocs(visible("carl")));
  await assertFails(getDocs(query(collection(as("bilal"), "posts/shown/comments"), limit(50))));
});

test("a blocked person cannot find out, and cannot unblock themselves", async () => {
  await assertFails(getDoc(doc(as("carl"), "users/asha/blocked/carl")));
  await assertFails(deleteDoc(doc(as("carl"), "users/asha/blocked/carl")));
});

test("public copies are read-only, and unknown paths are closed", async () => {
  await assertSucceeds(getDoc(doc(visitor(), "publicEvents/e1")));
  await assertFails(setDoc(doc(as("asha"), "publicEvents/e1"), { title: "Mine now" }));
  await assertFails(getDoc(doc(visitor(), "publicProfiles/asha")));
  await assertFails(getDocs(collection(as("bilal"), "publicProfiles")));
  for (const path of ["payments/p1", "users/asha", "settings/fees"]) {
    await assertFails(getDoc(doc(as("asha"), path)));
    await assertFails(setDoc(doc(as("asha"), path), { x: 1 }));
  }
});
