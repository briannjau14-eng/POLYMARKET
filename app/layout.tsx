import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "POLYMARKET NEXT — Tanzania Prediction Markets",
  description: "Explore what could happen next. Practice prediction markets with virtual credits, built for Tanzania.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}
