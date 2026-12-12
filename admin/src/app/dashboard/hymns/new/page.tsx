import type { Metadata } from 'next';
import Link from 'next/link';

import { PageHeader } from '@/components/admin/page-header';
import { HymnForm } from '@/components/admin/hymn-form';
import { createHymnAction } from '@/lib/actions/hymns';
import { requireAdminPage } from '@/lib/auth/admin';
import type { OccasionRecord, StageOption } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'إضافة لحن | ألحان',
};

export default async function NewHymnPage() {
  const { supabase } = await requireAdminPage();
  const [stagesResult, occasionsResult] = await Promise.all([
    supabase
      .from('stages')
      .select('id, name_ar')
      .order('sort_order', { ascending: true })
      .order('name_ar', { ascending: true }),
    supabase
      .from('occasions')
      .select('id, name')
      .order('sort_order', { ascending: true })
      .order('name', { ascending: true }),
  ]);

  const stages = (stagesResult.data ?? []) as StageOption[];
  const occasions = (occasionsResult.data ?? []) as Pick<OccasionRecord, 'id' | 'name'>[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="الألحان"
        title="إضافة لحن"
        description="أدخل النصوص الثلاثة، وارفع التسجيل الصوتي إن وُجد. يمكنك حفظ اللحن كمسودة ثم نشره لاحقاً."
      />
      <div className="mt-6">
        {stages.length === 0 ? (
          <div className="rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
            <p className="text-sm font-bold text-ink">أضف مرحلة أولاً.</p>
            <p className="mt-1 text-xs text-[#7b705c]">
              كل لحن يجب أن ينتمي إلى مرحلة دراسية.
            </p>
            <Link
              href="/dashboard/stages/new"
              className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
            >
              إضافة مرحلة
            </Link>
          </div>
        ) : (
          <HymnForm action={createHymnAction} stages={stages} occasions={occasions} />
        )}
      </div>
    </section>
  );
}
