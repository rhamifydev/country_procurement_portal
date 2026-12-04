import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "County Procurement Portal", description: "Secure county contracting and vendor procurement portal" };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}