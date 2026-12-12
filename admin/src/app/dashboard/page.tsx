import type { Metadata } from 'next';
import Link from 'next/link';
import {
  ArrowUpRight,
  CalendarDays,
  GraduationCap,
  Layers,
  Music2,
  Users,
} from 'lucide-react';

import { PageHeader, PrimaryLink } from '@/components/admin/page-header';
import { requireAdminPage } from '@/lib/auth/admin';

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

const contentLinks = [
  {
    href: '/dashboard/stages',
    title: 'المراحل',
    description: 'إضافة وتعديل المراحل الدراسية.',
    icon: Layers,
    accent: '#1d4e89',
  },
  {
    href: '/dashboard/classes',
    title: 'الفصول',
    description: 'فصول تابعة لكل مرحلة.',
    icon: GraduationCap,
    accent: '#2a7f7a',
  },
  {
    href: '/dashboard/occasions',
    title: 'المناسبات',
    description: 'المناسبات السنوية والصيام والأعياد.',
    icon: CalendarDays,
    accent: '#8a5a2b',
  },
  {
    href: '/dashboard/hymns',
    title: 'الألحان',
    description: 'النصوص الثلاثة والتسجيلات الصوتية والنشر.',
    icon: Music2,
    accent: '#b65a3c',
  },
];

export default async function DashboardPage() {
  const { supabase, profile } = await requireAdminPage();

  const [stages, classes, occasions, hymns, published, users] = await Promise.all([
    supabase.from('stages').select('id', { count: 'exact', head: true }),
    supabase.from('classes').select('id', { count: 'exact', head: true }),
    supabase.from('occasions').select('id', { count: 'exact', head: true }),
    supabase.from('hymns').select('id', { count: 'exact', head: true }),
    supabase
      .from('hymns')
      .select('id', { count: 'exact', head: true })
      .eq('is_published', true),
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
      label: 'المناسبات',
      description: 'المناسبات الطقسية',
      value: occasions.count ?? 0,
      icon: CalendarDays,
      accent: '#8a5a2b',
    },
    {
      label: 'الألحان المنشورة',
      description: `من أصل ${hymns.count ?? 0} لحناً`,
      value: published.count ?? 0,
      icon: Music2,
      accent: '#b65a3c',
    },
    {
      label: 'المستخدمون',
      description: 'الحسابات المسجلة',
      value: users.count ?? 0,
      icon: Users,
      accent: '#5b3f8c',
    },
  ];

  return (
    <div className="space-y-6">
      <section className="card-surface p-6 sm:p-8">
        <PageHeader
          eyebrow="نظرة عامة"
          title={`أهلاً، ${displayName}`}
          description="كل ما تحتاجه لإدارة محتوى الألحان من مكان واحد. ابدأ من قسم الألحان لإضافة نص جديد أو رفع تسجيل صوتي."
          action={<PrimaryLink href="/dashboard/hymns/new">إضافة لحن جديد</PrimaryLink>}
        />

        <div className="mt-6 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
          {stats.map((stat) => {
            const Icon = stat.icon;
            return (
              <article
                key={stat.label}
                className="rounded-2xl border border-[#efe4d4] bg-[#fffcf7] p-4"
              >
                <div className="flex items-start justify-between">
                  <span
                    className="flex size-9 items-center justify-center rounded-xl"
                    style={{ backgroundColor: `${stat.accent}1f`, color: stat.accent }}
                  >
                    <Icon aria-hidden="true" className="size-4" />
                  </span>
                  <span className="text-2xl font-extrabold tabular-nums text-ink">
                    {stat.value}
                  </span>
                </div>
                <h2 className="mt-3 text-sm font-extrabold text-ink">{stat.label}</h2>
                <p className="mt-1 text-[11px] leading-5 text-[#7b705c]">
                  {stat.description}
                </p>
              </article>
            );
          })}
        </div>
      </section>

      <section className="grid gap-4 lg:grid-cols-3">
        <div className="card-surface p-6 lg:col-span-2">
          <h2 className="text-lg font-extrabold text-ink">إدارة المحتوى</h2>
          <p className="mt-1 text-xs leading-6 text-[#7b705c]">
            كل عمليات الإضافة والتعديل والحذف تُتحقق من صلاحية المدير على الخادم.
          </p>

          <div className="mt-5 grid gap-3 sm:grid-cols-2">
            {contentLinks.map((item) => {
              const Icon = item.icon;
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  className="flex items-start gap-3 rounded-2xl border border-[#efe4d4] bg-[#fffcf7] p-4 transition hover:border-navy/30 hover:bg-white"
                >
                  <span
                    className="flex size-10 shrink-0 items-center justify-center rounded-xl"
                    style={{ backgroundColor: `${item.accent}1f`, color: item.accent }}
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
                </Link>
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
                مدير النظام
              </dd>
            </div>
          </dl>

          <div className="mt-auto rounded-2xl bg-gold/10 p-4 text-xs leading-6 text-[#6e5220]">
            تطبيق الجوال مخصص لأبناء المدرسة. هذه اللوحة لإدارة البيانات والمحتوى فقط.
          </div>
        </aside>
      </section>
    </div>
  );
}
