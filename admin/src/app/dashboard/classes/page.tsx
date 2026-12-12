import type { Metadata } from 'next';
import Link from 'next/link';
import { Plus } from 'lucide-react';

import { DeleteButton } from '@/components/admin/delete-button';
import { PageHeader, PrimaryLink } from '@/components/admin/page-header';
import { deleteClassAction } from '@/lib/actions/classes';
import { requireAdminPage } from '@/lib/auth/admin';

export const metadata: Metadata = {
  title: 'الفصول | ألحان',
};

const DAY_LABELS = [
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
];

type ClassRow = {
  id: string;
  name_ar: string;
  name_en: string | null;
  teacher_name: string | null;
  day_of_week: number | null;
  is_active: boolean;
  stage: { name_ar: string } | null;
};

export default async function ClassesPage() {
  const { supabase } = await requireAdminPage();

  const { data, error } = await supabase
    .from('classes')
    .select(
      'id, name_ar, name_en, teacher_name, day_of_week, is_active, stage:stages(name_ar)',
    )
    .order('name_ar', { ascending: true });

  const classes = (data ?? []) as unknown as ClassRow[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المحتوى"
        title="الفصول"
        description="كل فصل تابع لمرحلة. أضف الفصول وحدّد المعلم والموعد إن رغبت."
        action={
          <PrimaryLink href="/dashboard/classes/new">
            <Plus aria-hidden="true" className="size-4" />
            إضافة فصل
          </PrimaryLink>
        }
      />

      {error ? (
        <p
          role="alert"
          className="mt-6 rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700"
        >
          تعذر تحميل الفصول: {error.message}
        </p>
      ) : null}

      {classes.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
          <p className="text-sm font-bold text-ink">لا توجد فصول بعد.</p>
          <p className="mt-1 text-xs text-[#7b705c]">
            أضف مرحلة أولاً إن لم تكن موجودة، ثم أنشئ فصولها.
          </p>
          <div className="mt-4 flex flex-wrap justify-center gap-2">
            <Link
              href="/dashboard/stages/new"
              className="inline-flex items-center gap-2 rounded-2xl border border-[#e3d4c0] bg-white px-4 py-2.5 text-sm font-bold text-ink"
            >
              إضافة مرحلة
            </Link>
            <Link
              href="/dashboard/classes/new"
              className="inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
            >
              <Plus aria-hidden="true" className="size-4" />
              إضافة فصل
            </Link>
          </div>
        </div>
      ) : (
        <div className="mt-6 overflow-x-auto rounded-2xl border border-[#efe4d4]">
          <table className="w-full min-w-[700px] border-collapse text-right text-sm">
            <thead className="bg-[#fffcf7] text-xs text-[#7b705c]">
              <tr>
                <th className="px-4 py-3 font-bold">الفصل</th>
                <th className="px-4 py-3 font-bold">المرحلة</th>
                <th className="px-4 py-3 font-bold">المعلم</th>
                <th className="px-4 py-3 font-bold">الموعد</th>
                <th className="px-4 py-3 font-bold">الحالة</th>
                <th className="px-4 py-3 font-bold">إجراءات</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#f1e7da] bg-white">
              {classes.map((item) => (
                <tr key={item.id}>
                  <td className="px-4 py-3">
                    <p className="font-extrabold text-ink">{item.name_ar}</p>
                    {item.name_en ? (
                      <p className="mt-1 text-xs text-[#7b705c]" dir="ltr">
                        {item.name_en}
                      </p>
                    ) : null}
                  </td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {item.stage?.name_ar ?? '—'}
                  </td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {item.teacher_name ?? '—'}
                  </td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {item.day_of_week === null
                      ? '—'
                      : (DAY_LABELS[item.day_of_week] ?? '—')}
                  </td>
                  <td className="px-4 py-3">
                    <span
                      className={`rounded-full px-2.5 py-1 text-[11px] font-bold ${
                        item.is_active
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-[#f4efe6] text-[#7b705c]'
                      }`}
                    >
                      {item.is_active ? 'نشط' : 'غير نشط'}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap items-center gap-2">
                      <Link
                        href={`/dashboard/classes/${item.id}/edit`}
                        className="rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 text-xs font-bold text-ink transition hover:border-navy hover:text-navy"
                      >
                        تعديل
                      </Link>
                      <DeleteButton
                        action={deleteClassAction}
                        id={item.id}
                        entityLabel="الفصل"
                        confirmMessage={`هل أنت متأكد من حذف الفصل «${item.name_ar}»؟`}
                      />
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}
