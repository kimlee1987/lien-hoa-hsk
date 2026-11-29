import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = {
  title: "Liên Hoa HSK | Học tiếng Trung HSK 1–9",
  description: "Nền tảng học tiếng Trung từ HSK 1 đến HSK 9 của Liên Hoa Global Education.",
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="vi"><body>{children}</body></html>;
}