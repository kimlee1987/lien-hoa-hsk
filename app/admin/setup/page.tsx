"use client";
import Link from "next/link";
export default function AdminSetup(){const sql=`with target_emails(email) as (
  values ('stylechic1987@gmail.com'), ('khucminhhaibhu@gmail.com')
), verified_accounts as (
  select u.id
  from auth.users u
  join target_emails t on lower(u.email)=t.email
  where u.email_confirmed_at is not null
), roles_to_grant as (
  select id as user_id, role
  from verified_accounts
  cross join unnest(array['superadmin','admin']::text[]) as role
)
insert into public.user_roles(user_id,role)
select user_id,role from roles_to_grant
on conflict (user_id,role) do nothing
returning user_id,role;`;return <main className="min-h-screen bg-slate-50 p-5 sm:p-8"><div className="max-w-3xl mx-auto"><Link href="/" className="text-emerald-700 underline text-sm">← Learner Portal</Link><h1 className="text-3xl font-bold mt-4">Cấp Super Admin – Liên Hoa HSK</h1><p className="text-slate-600 mt-3">Hai tài khoản được chỉ định. Cần đăng ký và xác minh email trước. SQL chỉ cấp quyền cho đúng hai email này, thêm cả role superadmin và admin để tương thích CMS. Không có cơ chế tự nâng quyền công khai.</p><ul className="list-disc pl-5 mt-4 space-y-1"><li>stylechic1987@gmail.com</li><li>khucminhhaibhu@gmail.com</li></ul><ol className="list-decimal pl-5 mt-5 space-y-2"><li>Đăng ký hai email tại <Link href="/account" className="text-emerald-700 underline">Tài khoản</Link>, xác minh email.</li><li>Đảm bảo migration role superadmin đã chạy trên Supabase trước.</li><li>Vào Supabase Dashboard → SQL Editor → đúng project Liên Hoa HSK.</li><li>Chạy SQL dưới đây; chỉ các email đã xác minh mới được cấp. Tài khoản chưa tồn tại sẽ không được thêm.</li><li>Đăng nhập lại/refresh token, rồi mở Super Admin Portal.</li></ol><section className="bg-slate-900 text-slate-100 rounded-2xl p-4 mt-5 overflow-auto"><pre className="text-xs whitespace-pre-wrap">{sql}</pre></section><button onClick={()=>navigator.clipboard?.writeText(sql)} className="mt-3 rounded-xl bg-emerald-700 text-white px-4 py-3">Sao chép SQL cấp quyền</button><div className="border bg-amber-50 text-amber-900 rounded-xl p-4 mt-5"><strong>Kiểm soát bảo mật:</strong> chỉ chạy trong SQL Editor của project Liên Hoa HSK, kiểm tra đúng email trước khi thực thi. Không chia sẻ service-role key, không bật bootstrap admin cho người đăng ký.</div><Link href="/superadmin" className="inline-block mt-5 rounded-xl border px-4 py-3">Mở Super Admin Portal</Link></div></main>}
