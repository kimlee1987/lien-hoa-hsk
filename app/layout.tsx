import type {Metadata,Viewport} from "next";
import "./globals.css";

export const metadata:Metadata={
 title:{default:"Liên Hoa HSK | Học tiếng Trung HSK 1–9",template:"%s | Liên Hoa HSK"},
 description:"Nền tảng học tiếng Trung từ HSK 1 đến HSK 9 của Liên Hoa Global Education.",
 applicationName:"Liên Hoa HSK",
};
export const viewport:Viewport={
 width:"device-width",
 initialScale:1,
 themeColor:"#065f46",
};
export default function RootLayout({children}:{children:React.ReactNode}){
 return <html lang="vi"><body>{children}</body></html>;
}
