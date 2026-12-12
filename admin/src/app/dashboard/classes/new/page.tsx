import type { Metadata } from 'next';
import Link from 'next/link';

import { PageHeader } from '@/components/admin/page-header';
import { ClassForm } from '@/components/admin/class-form';
import { createClassAction } from '@/lib/actions/classes';
import { requireAdminPage } from '@/lib/auth/admin';
import type { StageOption } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'إضافة فصل | ألحان',
};

export default async function NewClassPage() {
  const { supabase } = await requireAdminPage();
  const { data } = await supabase
    .from('stages')
    .select('id, name_ar')
    .order('sort_order', { ascending: true })
    .order('name_ar', { ascending: true });

  const stages = (data ?? []) as StageOption[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="الفصول"
        title="إضافة فصل"
        description="اختر المرحلة التابعة للفصل ثم أدخل بياناته."
      />
      <div className="mt-6">
        {stages.length === 0 ? (
          <div className="rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
            <p className="text-sm font-bold text-ink">أضف مرحلة أولاً.</p>
            <p className="mt-1 text-xs text-[#7b705c]">
              لا يمكن إنشاء فصل بدون مرحلة مرتبطة به.
            </p>
            <Link
              href="/dashboard/stages/new"
              className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
            >
              إضافة مرحلة
            </Link>
          </div>
        ) : (
          <ClassForm action={createClassAction} stages={stages} />
        )}
      </div>
    </section>
  );
}
