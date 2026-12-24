import { readFileSync } from "node:fs";
import { assertFails, assertSucceeds, initializeTestEnvironment, type RulesTestEnvironment } from "@firebase/rules-unit-testing";
import { deleteObject, getBytes, ref, uploadBytes } from "firebase/storage";
import { afterAll, beforeAll, beforeEach, test } from "vitest";

let env: RulesTestEnvironment;
const jpeg = { contentType: "image/jpeg" };
const small = new Uint8Array(10);

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-bigshor",
    storage: { rules: readFileSync("../storage_rules/storage.rules", "utf8") },
  });
});
afterAll(() => env.cleanup());
beforeEach(async () => {
  await env.clearStorage();
  await env.withSecurityRulesDisabled(async (ctx) => {
    for (const path of ["uploads/asha/old.jpg", "public/e1/cover.jpg", "documents/b1/licence.jpg"]) await uploadBytes(ref(ctx.storage(), path), small, jpeg);
  });
});
const as = (uid: string) => env.authenticatedContext(uid).storage();

test("you upload only your own images, within limits, and cannot swap them later", async () => {
  await assertSucceeds(uploadBytes(ref(as("asha"), "uploads/asha/new.jpg"), small, jpeg));
  await assertFails(uploadBytes(ref(as("asha"), "uploads/asha/old.jpg"), small, jpeg));
  await assertFails(uploadBytes(ref(as("bilal"), "uploads/asha/new2.jpg"), small, jpeg));
  await assertFails(uploadBytes(ref(as("asha"), "uploads/asha/page.html"), small, { contentType: "text/html" }));
  await assertFails(uploadBytes(ref(as("asha"), "uploads/asha/vector.svg"), small, { contentType: "image/svg+xml" }));
  await assertFails(uploadBytes(ref(as("asha"), "uploads/asha/big.jpg"), new Uint8Array(10 * 1024 * 1024 + 1), jpeg));
  await assertFails(deleteObject(ref(as("asha"), "uploads/asha/old.jpg")));
});

test("unchecked uploads are private, checked media is public, documents are closed to every app", async () => {
  await assertSucceeds(getBytes(ref(as("asha"), "uploads/asha/old.jpg")));
  await assertFails(getBytes(ref(as("bilal"), "uploads/asha/old.jpg")));
  await assertSucceeds(getBytes(ref(env.unauthenticatedContext().storage(), "public/e1/cover.jpg")));
  await assertFails(uploadBytes(ref(as("asha"), "public/e1/mine.jpg"), small, jpeg));
  await assertFails(getBytes(ref(as("asha"), "documents/b1/licence.jpg")));
  await assertFails(uploadBytes(ref(as("asha"), "documents/b1/fake.jpg"), small, jpeg));
});
