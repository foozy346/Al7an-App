import type { Metadata } from 'next';
import Link from 'next/link';
import { Plus } from 'lucide-react';

import { DeleteButton } from '@/components/admin/delete-button';
import { PageHeader, PrimaryLink } from '@/components/admin/page-header';
import { deleteStageAction } from '@/lib/actions/stages';
import { requireAdminPage } from '@/lib/auth/admin';
import type { StageRecord } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'المراحل | ألحان',
};

export default async function StagesPage() {
  const { supabase } = await requireAdminPage();

  const { data, error } = await supabase
    .from('stages')
    .select('id, name_ar, name_en, description, sort_order, is_active')
    .order('sort_order', { ascending: true })
    .order('name_ar', { ascending: true });

  const stages = (data ?? []) as StageRecord[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المحتوى"
        title="المراحل الدراسية"
        description="أضف المراحل التي تنتمي إليها الفصول والألحان. حذف مرحلة مرتبطة بألحان ممنوع حتى تنقل الألحان."
        action={
          <PrimaryLink href="/dashboard/stages/new">
            <Plus aria-hidden="true" className="size-4" />
            إضافة مرحلة
          </PrimaryLink>
        }
      />

      {error ? (
        <p
          role="alert"
          className="mt-6 rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700"
        >
          تعذر تحميل المراحل: {error.message}
        </p>
      ) : null}

      {stages.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
          <p className="text-sm font-bold text-ink">لا توجد مراحل بعد.</p>
          <p className="mt-1 text-xs text-[#7b705c]">
            أضف أول مرحلة قبل إنشاء الفصول والألحان.
          </p>
          <Link
            href="/dashboard/stages/new"
            className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
          >
            <Plus aria-hidden="true" className="size-4" />
            إضافة مرحلة
          </Link>
        </div>
      ) : (
        <div className="mt-6 overflow-x-auto rounded-2xl border border-[#efe4d4]">
          <table className="w-full min-w-[640px] border-collapse text-right text-sm">
            <thead className="bg-[#fffcf7] text-xs text-[#7b705c]">
              <tr>
                <th className="px-4 py-3 font-bold">المرحلة</th>
                <th className="px-4 py-3 font-bold">الاسم الإنجليزي</th>
                <th className="px-4 py-3 font-bold">الترتيب</th>
                <th className="px-4 py-3 font-bold">الحالة</th>
                <th className="px-4 py-3 font-bold">إجراءات</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#f1e7da] bg-white">
              {stages.map((stage) => (
                <tr key={stage.id}>
                  <td className="px-4 py-3">
                    <p className="font-extrabold text-ink">{stage.name_ar}</p>
                    {stage.description ? (
                      <p className="mt-1 line-clamp-2 text-xs text-[#7b705c]">
                        {stage.description}
                      </p>
                    ) : null}
                  </td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]" dir="ltr">
                    {stage.name_en ?? '—'}
                  </td>
                  <td className="px-4 py-3 tabular-nums">{stage.sort_order}</td>
                  <td className="px-4 py-3">
                    <span
                      className={`rounded-full px-2.5 py-1 text-[11px] font-bold ${
                        stage.is_active
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-[#f4efe6] text-[#7b705c]'
                      }`}
                    >
                      {stage.is_active ? 'نشطة' : 'غير نشطة'}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap items-center gap-2">
                      <Link
                        href={`/dashboard/stages/${stage.id}/edit`}
                        className="rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 text-xs font-bold text-ink transition hover:border-navy hover:text-navy"
                      >
                        تعديل
                      </Link>
                      <DeleteButton
                        action={deleteStageAction}
                        id={stage.id}
                        entityLabel="المرحلة"
                        confirmMessage={`هل أنت متأكد من حذف المرحلة «${stage.name_ar}»؟`}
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
