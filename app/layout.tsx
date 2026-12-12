import type { Metadata } from "next";
import "@fontsource-variable/inter";
import "@fontsource-variable/fraunces";
import "./globals.css";
import "./soz.css";

export const metadata: Metadata = {
  title: "söz. — Kendi hızında ilerle",
  description: "Nefes egzersizleri ve günlük konuşma provalarıyla sesine biraz zaman ayır.",
  applicationName: "söz.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="tr">
      <body>{children}</body>
    </html>
  );
}
