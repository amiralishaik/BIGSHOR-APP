import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { isUuid } from "@/lib/events";

// Profiles are only readable in the app, by people who may see them. This page never says whose code it is.
export const metadata: Metadata = { title: "A BIGSHOR profile", robots: { index: false, follow: false } };

export default async function Profile({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!isUuid(id)) notFound();
  return (
    <main className="reading">
      <h1>Someone shared their BIGSHOR profile</h1>
      <p>Profiles open in the app, where people choose who sees what.</p>
      <p className="book"><a className="button" href={`bigshor://app/p/${id}`}>Open in the BIGSHOR app</a><span className="muted">If nothing opens, install BIGSHOR on this phone first.</span></p>
    </main>
  );
}
