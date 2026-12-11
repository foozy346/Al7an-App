import type { Metadata } from 'next';
import { redirect } from 'next/navigation';
import {
  ArrowUpRight,
  Church,
  GraduationCap,
  Layers,
  LogOut,
  Megaphone,
  ShieldCheck,
  Users,
} from 'lucide-react';

import type { Profile } from '@/lib/auth/profile';
import { createClient } from '@/lib/supabase/server';

export const metadata: Metadata = {
  title: 'لوحة الإدارة | ألحان',
};

type StatCard = {
  label: string;
  description: string;
  value: number;
  icon: typeof Layers;
  accent: string;
};

export default async function DashboardPage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user) {
    redirect('/login');
  }

  const { data: profileData } = await supabase
    .from('profiles')
    .select('id, email, full_name, role')
    .eq('id', user.id)
    .maybeSingle();

  const profile = profileData as Profile | null;

  if (!profile || profile.role !== 'admin') {
    redirect('/no-access');
  }

  const [stages, classes, users] = await Promise.all([
    supabase.from('stages').select('id', { count: 'exact', head: true }),
    supabase.from('classes').select('id', { count: 'exact', head: true }),
    supabase.from('profiles').select('id', { count: 'exact', head: true }),
  ]);

  const displayName = profile.full_name?.trim() || profile.email;

  const stats: StatCard[] = [
    {
      label: 'المراحل',
      description: 'المراحل الدراسية المسجلة',
      value: stages.count ?? 0,
      icon: Layers,
      accent: '#1d4e89',
    },
    {
      label: 'الفصول',
      description: 'الفصول التابعة للمراحل',
      value: classes.count ?? 0,
      icon: GraduationCap,
      accent: '#2a7f7a',
    },
    {
      label: 'المستخدمون',
      description: 'الحسابات المسجلة في النظام',
      value: users.count ?? 0,
      icon: Users,
      accent: '#8a5a2b',
    },
  ];

  return (
    <div className="min-h-dvh bg-cream">
      <header className="bg-brand-gradient pb-16 text-white">
        <div className="mx-auto max-w-6xl px-5 pt-6 sm:px-8">
          <nav className="flex items-center justify-between gap-4">
            <div className="flex items-center gap-3">
              <span className="flex size-11 items-center justify-center rounded-full border border-gold/50 bg-white/10">
                <Church aria-hidden="true" className="size-5 text-gold" />
              </span>
              <div>
                <p className="text-sm font-extrabold leading-4">كنيسة مارجرجس الروماني</p>
                <p className="mt-1 text-[11px] font-medium text-white/65">
                  مدرسة الشمامسة - نزلة حنا
                </p>
              </div>
            </div>

            <div className="flex items-center gap-3">
              <span className="hidden items-center gap-2 rounded-full border border-gold/30 bg-gold/15 px-3 py-1.5 text-[11px] font-bold text-gold sm:inline-flex">
                <ShieldCheck aria-hidden="true" className="size-3.5" />
                مدير النظام
              </span>
              <form action="/auth/signout" method="post">
                <button
                  type="submit"
                  className="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-4 py-2 text-xs font-bold text-white transition hover:bg-white/20"
                >
                  <LogOut aria-hidden="true" className="size-4" />
                  تسجيل الخروج
                </button>
              </form>
            </div>
          </nav>

          <div className="mt-12 max-w-2xl">
            <p className="text-sm font-bold text-gold">لوحة الإدارة</p>
            <h1 className="mt-3 text-3xl font-extrabold leading-tight sm:text-4xl">
              أهلاً، {displayName}
            </h1>
            <p className="mt-4 text-sm leading-7 text-white/70">
              نظرة سريعة على بيانات المدرسة. إدارة المراحل والفصول والحسابات ستكون متاحة
              من هذه اللوحة في المرحلة القادمة.
            </p>
          </div>
        </div>
      </header>

      <main className="mx-auto -mt-10 max-w-6xl px-5 pb-16 sm:px-8">
        <section className="grid gap-4 sm:grid-cols-3">
          {stats.map((stat) => {
            const Icon = stat.icon;
            return (
              <article key={stat.label} className="card-surface p-5">
                <div className="flex items-start justify-between">
                  <span
                    className="flex size-11 items-center justify-center rounded-2xl"
                    style={{
                      backgroundColor: `${stat.accent}1f`,
                      color: stat.accent,
                    }}
                  >
                    <Icon aria-hidden="true" className="size-5" />
                  </span>
                  <span className="text-3xl font-extrabold tabular-nums text-ink">
                    {stat.value}
                  </span>
                </div>
                <h2 className="mt-5 text-base font-extrabold text-ink">{stat.label}</h2>
                <p className="mt-1 text-xs leading-5 text-[#7b705c]">
                  {stat.description}
                </p>
              </article>
            );
          })}
        </section>

        <section className="mt-8 grid gap-4 lg:grid-cols-3">
          <div className="card-surface p-6 lg:col-span-2">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-extrabold text-ink">إدارة المحتوى</h2>
              <span className="rounded-full bg-sand px-3 py-1 text-[11px] font-bold text-[#7b5a24]">
                المرحلة الثانية
              </span>
            </div>

            <div className="mt-5 grid gap-3 sm:grid-cols-2">
              {[
                {
                  title: 'إدارة المراحل',
                  description: 'إضافة وتعديل المراحل الدراسية.',
                  icon: Layers,
                  accent: '#1d4e89',
                },
                {
                  title: 'إدارة الفصول',
                  description: 'ربط الفصول بالمراحل والمستخدمين.',
                  icon: GraduationCap,
                  accent: '#2a7f7a',
                },
                {
                  title: 'إدارة المستخدمين',
                  description: 'مراجعة الحسابات وتحديد الصلاحيات.',
                  icon: Users,
                  accent: '#8a5a2b',
                },
                {
                  title: 'الإعلانات',
                  description: 'نشر إعلانات ورسائل لأبناء المدرسة.',
                  icon: Megaphone,
                  accent: '#b65a3c',
                },
              ].map((item) => {
                const Icon = item.icon;
                return (
                  <div
                    key={item.title}
                    className="flex items-start gap-3 rounded-2xl border border-[#efe4d4] bg-[#fffcf7] p-4"
                  >
                    <span
                      className="flex size-10 shrink-0 items-center justify-center rounded-xl"
                      style={{
                        backgroundColor: `${item.accent}1f`,
                        color: item.accent,
                      }}
                    >
                      <Icon aria-hidden="true" className="size-4.5" />
                    </span>
                    <div>
                      <p className="flex items-center gap-1 text-sm font-extrabold text-ink">
                        {item.title}
                        <ArrowUpRight
                          aria-hidden="true"
                          className="size-3.5 text-[#a09884]"
                        />
                      </p>
                      <p className="mt-1 text-xs leading-5 text-[#7b705c]">
                        {item.description}
                      </p>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          <aside className="card-surface flex flex-col p-6">
            <h2 className="text-lg font-extrabold text-ink">بيانات الحساب</h2>
            <dl className="mt-5 space-y-4 text-sm">
              <div>
                <dt className="text-xs font-bold text-[#9b927f]">الاسم</dt>
                <dd className="mt-1 font-bold text-ink">{displayName}</dd>
              </div>
              <div>
                <dt className="text-xs font-bold text-[#9b927f]">البريد الإلكتروني</dt>
                <dd className="mt-1 break-all font-medium text-ink" dir="ltr">
                  {profile.email}
                </dd>
              </div>
              <div>
                <dt className="text-xs font-bold text-[#9b927f]">نوع الحساب</dt>
                <dd className="mt-2 inline-flex items-center gap-1.5 rounded-full bg-navy/10 px-3 py-1 text-xs font-bold text-navy">
                  <ShieldCheck aria-hidden="true" className="size-3.5" />
                  مدير النظام
                </dd>
              </div>
            </dl>

            <div className="mt-auto rounded-2xl bg-gold/10 p-4 text-xs leading-6 text-[#6e5220]">
              تطبيق الجوال متاح لأبناء المدرسة لمتابعة الدروس والملفات. هذه اللوحة مخصصة
              لإدارة البيانات.
            </div>
          </aside>
        </section>
      </main>
    </div>
  );
}
