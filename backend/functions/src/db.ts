import pg from "pg";

export type Query = (text: string, values?: unknown[]) => Promise<pg.QueryResult>;

export interface FirebaseAccount {
  uid: string;
  email: string | null;
  phone: string | null;
}

/**
 * The only way the server reaches PostgreSQL. The login has no rights of its own, so work happens inside a
 * transaction that first takes a role: a signed-in person, whose row-level security applies, or the server.
 */
export class Database {
  constructor(private readonly pool: pg.Pool) {}

  static connect(url: string): Database {
    const pool = new pg.Pool({ connectionString: url, max: 5, connectionTimeoutMillis: 5_000, statement_timeout: 15_000 });
    // Without a listener, a connection dropped while idle would end the process.
    pool.on("error", (error) => console.error(JSON.stringify({ severity: "ERROR", message: "idle database connection failed", error: error.message })));
    return new Database(pool);
  }

  /** Runs `work` as this person, under the same access rules as every other request of theirs. */
  asPerson<T>(personId: string, work: (query: Query) => Promise<T>): Promise<T> {
    return this.transaction("authenticated", personId, work);
  }

  /** Runs `work` with the server's rights. Only for steps no person may do themselves. */
  asServer<T>(work: (query: Query) => Promise<T>): Promise<T> {
    return this.transaction("service_role", "", work);
  }

  async personFor(account: FirebaseAccount): Promise<string> {
    return this.asServer(async (query) => {
      const { rows } = await query("select private.person_for_firebase($1, $2, $3) as id", [account.uid, account.email, account.phone]);
      return rows[0].id as string;
    });
  }

  async close(): Promise<void> {
    await this.pool.end();
  }

  private async transaction<T>(role: "authenticated" | "service_role", personId: string, work: (query: Query) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    let broken: Error | undefined;
    try {
      await client.query("begin");
      // Both settings end with the transaction, so the next request on this connection starts clean.
      await client.query(`set local role ${role}`);
      await client.query("select set_config('request.jwt.claim.sub', $1, true)", [personId]);
      const result = await work((text, values) => client.query(text, values));
      await client.query("commit");
      return result;
    } catch (error) {
      await client.query("rollback").catch((e: Error) => { broken = e; });
      throw error;
    } finally {
      client.release(broken); // a connection that could not roll back is thrown away, not reused
    }
  }
}
