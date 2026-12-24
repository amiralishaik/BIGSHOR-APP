// Runs against the database that backend/database/test.sh --keep leaves behind.
import pg from "pg";
import { afterAll, expect, test } from "vitest";
import { Database } from "../../src/db.js";

const url = process.env.API_DATABASE_URL;
if (!url) throw new Error("Set API_DATABASE_URL to the bigshor_api login of a test database");
const db = Database.connect(url);
afterAll(() => db.close());
const account = (uid: string) => ({ uid, email: null, phone: null });

test("simultaneous first sign-ins make one person", async () => {
  const uid = `race-${Date.now()}`;
  const ids = await Promise.all(Array.from({ length: 20 }, () => db.personFor(account(uid))));
  expect(new Set(ids).size).toBe(1);
});

test("a person sees their own profile and cannot change anyone else's", async () => {
  const [a, b] = await Promise.all([db.personFor(account(`a-${Date.now()}`)), db.personFor(account(`b-${Date.now()}`))]);
  for (const [id, name] of [[a, "Asha"], [b, "Bilal"]] as const) {
    await db.asServer((q) => q("insert into profiles (id, username, full_name, date_of_birth) values ($1, $2, $3, '1990-01-01')",
      [id, `u${id.slice(0, 8)}`, name]));
  }
  const mine = await db.asPerson(a, (q) => q("select id, full_name from my_profile()"));
  expect(mine.rows).toEqual([{ id: a, full_name: "Asha" }]);
  const changed = await db.asPerson(a, (q) => q("update profiles set full_name = 'Hacked' where id = $1", [b]));
  expect(changed.rowCount).toBe(0);
  await expect(db.asPerson(a, (q) => q("select date_of_birth from profiles where id = $1", [b]))).rejects.toThrow("permission denied");
});

test("the login can read nothing until it takes a role", async () => {
  const client = new pg.Client({ connectionString: url });
  await client.connect();
  try {
    await expect(client.query("select 1 from orders")).rejects.toThrow("permission denied");
  } finally {
    await client.end();
  }
});

test("a failed step undoes the whole transaction and leaves no identity behind", async () => {
  const person = await db.personFor(account(`undo-${Date.now()}`));
  const username = `x${person.slice(0, 8)}`;
  await expect(db.asServer(async (q) => {
    await q("insert into profiles (id, username, full_name, date_of_birth) values ($1, $2, 'Gone', '1990-01-01')", [person, username]);
    throw new Error("sold_out");
  })).rejects.toThrow("sold_out");
  expect((await db.asPerson(person, (q) => q("select * from my_profile()"))).rowCount).toBe(0);
  expect((await db.asServer((q) => q("select auth.uid() as id"))).rows).toEqual([{ id: null }]);
});
