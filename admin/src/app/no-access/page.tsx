import type { Metadata } from 'next';
import Link from 'next/link';
import { redirect } from 'next/navigation';
import { Church, LogOut, ShieldAlert } from 'lucide-react';

import { createClient } from '@/lib/supabase/server';

export const metadata: Metadata = {
  title: 'لا يوجد صلاحية | ألحان',
};

export default async function NoAccessPage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    redirect('/login');
  }

  const { data: profile } = await supabase
    .from('profiles')
    .select('role, email')
    .eq('id', user.id)
    .maybeSingle();

  if (profile?.role === 'admin') {
    redirect('/dashboard');
  }

  return (
    <main className="flex min-h-dvh items-center justify-center bg-cream px-5 py-12">
      <div className="w-full max-w-lg rounded-[2rem] border border-[#e9dccb] bg-white p-8 text-center shadow-soft sm:p-10">
        <span className="mx-auto flex size-16 items-center justify-center rounded-full bg-gold/15">
          <ShieldAlert aria-hidden="true" className="size-8 text-[#8a6420]" />
        </span>

        <p className="mt-6 text-sm font-bold text-gold">كنيسة مارجرجس الروماني</p>
        <h1 className="mt-2 text-2xl font-extrabold text-ink">
          هذا الحساب لا يملك صلاحية لوحة الإدارة
        </h1>
        <p className="mt-4 text-sm leading-7 text-[#6b6252]">
          تم تسجيل دخولك بنجاح، لكن لوحة الإدارة مخصصة لمسؤولي الخدمة فقط. يمكنك استخدام
          تطبيق الجوال لمتابعة الدروس والملفات، أو التواصل مع مسؤول النظام لترقية حسابك.
        </p>
        <p className="mt-4 text-xs font-medium text-[#8a7f6b]" dir="ltr">
          {profile?.email ?? user.email}
        </p>

        <div className="mt-8 flex flex-col gap-3 sm:flex-row sm:justify-center">
          <form action="/auth/signout" method="post">
            <button type="submit" className="btn-outline w-full sm:w-auto">
              <LogOut aria-hidden="true" className="size-4" />
              تسجيل الخروج
            </button>
          </form>
          <Link
            href="/login"
            className="inline-flex items-center justify-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white transition hover:bg-navy-bright"
          >
            <Church aria-hidden="true" className="size-4 text-gold" />
            العودة لتسجيل الدخول
          </Link>
        </div>
      </div>
    </main>
  );
}
