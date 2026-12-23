"use client";
export const PrintButton = ({ children }: { children: string }) => <button className="quiet" onClick={() => window.print()}>{children}</button>;
