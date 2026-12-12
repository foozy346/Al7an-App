import type { Metadata } from 'next';
import Link from 'next/link';
import { Plus } from 'lucide-react';

import { DeleteButton } from '@/components/admin/delete-button';
import { PageHeader, PrimaryLink } from '@/components/admin/page-header';
import { deleteOccasionAction } from '@/lib/actions/occasions';
import { requireAdminPage } from '@/lib/auth/admin';
import type { OccasionRecord } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'المناسبات | ألحان',
};

const TYPE_LABELS: Record<OccasionRecord['type'], string> = {
  annual: 'سنوية',
  fasting: 'صيام',
  joyful: 'فرح',
  holy_week: 'أسبوع الآلام',
  feast: 'عيد',
};

export default async function OccasionsPage() {
  const { supabase } = await requireAdminPage();

  const { data, error } = await supabase
    .from('occasions')
    .select('id, name, type, sort_order')
    .order('sort_order', { ascending: true })
    .order('name', { ascending: true });

  const occasions = (data ?? []) as OccasionRecord[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المحتوى"
        title="المناسبات الطقسية"
        description="اربط الألحان بالمناسبات السنوية والصيام والأعياد. حذف مناسبة يترك ألحانها بدون مناسبة."
        action={
          <PrimaryLink href="/dashboard/occasions/new">
            <Plus aria-hidden="true" className="size-4" />
            إضافة مناسبة
          </PrimaryLink>
        }
      />

      {error ? (
        <p
          role="alert"
          className="mt-6 rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700"
        >
          تعذر تحميل المناسبات: {error.message}
        </p>
      ) : null}

      {occasions.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
          <p className="text-sm font-bold text-ink">لا توجد مناسبات بعد.</p>
          <p className="mt-1 text-xs text-[#7b705c]">
            المناسبات اختيارية للألحان، لكنها تساعد في التصفية والتنظيم.
          </p>
          <Link
            href="/dashboard/occasions/new"
            className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
          >
            <Plus aria-hidden="true" className="size-4" />
            إضافة مناسبة
          </Link>
        </div>
      ) : (
        <div className="mt-6 overflow-x-auto rounded-2xl border border-[#efe4d4]">
          <table className="w-full min-w-[560px] border-collapse text-right text-sm">
            <thead className="bg-[#fffcf7] text-xs text-[#7b705c]">
              <tr>
                <th className="px-4 py-3 font-bold">المناسبة</th>
                <th className="px-4 py-3 font-bold">النوع</th>
                <th className="px-4 py-3 font-bold">الترتيب</th>
                <th className="px-4 py-3 font-bold">إجراءات</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#f1e7da] bg-white">
              {occasions.map((occasion) => (
                <tr key={occasion.id}>
                  <td className="px-4 py-3 font-extrabold text-ink">{occasion.name}</td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {TYPE_LABELS[occasion.type]}
                  </td>
                  <td className="px-4 py-3 tabular-nums">{occasion.sort_order}</td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap items-center gap-2">
                      <Link
                        href={`/dashboard/occasions/${occasion.id}/edit`}
                        className="rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 text-xs font-bold text-ink transition hover:border-navy hover:text-navy"
                      >
                        تعديل
                      </Link>
                      <DeleteButton
                        action={deleteOccasionAction}
                        id={occasion.id}
                        entityLabel="المناسبة"
                        confirmMessage={`هل أنت متأكد من حذف المناسبة «${occasion.name}»؟ ستبقى الألحان بدون مناسبة.`}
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
