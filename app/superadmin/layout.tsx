import SuperAdminGuard from "@/components/SuperAdminGuard";
import SuperAdminSidebar from "@/components/SuperAdminSidebar";
export default function SuperAdminLayout({ children }: { children: React.ReactNode }) {
  return <SuperAdminGuard><div className="min-h-screen lg:flex bg-slate-50"><SuperAdminSidebar /><main className="flex-1 min-w-0 p-5 sm:p-7 lg:p-9">{children}</main></div></SuperAdminGuard>;
}
