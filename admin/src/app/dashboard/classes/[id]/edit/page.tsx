import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { PageHeader } from '@/components/admin/page-header';
import { ClassForm } from '@/components/admin/class-form';
import { updateClassAction } from '@/lib/actions/classes';
import { requireAdminPage } from '@/lib/auth/admin';
import type { ClassRecord, StageOption } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'تعديل فصل | ألحان',
};

export default async function EditClassPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const { supabase } = await requireAdminPage();

  const [classResult, stagesResult] = await Promise.all([
    supabase
      .from('classes')
      .select(
        'id, stage_id, name_ar, name_en, description, teacher_name, day_of_week, starts_at, duration_minutes, is_active',
      )
      .eq('id', id)
      .maybeSingle(),
    supabase
      .from('stages')
      .select('id, name_ar')
      .order('sort_order', { ascending: true })
      .order('name_ar', { ascending: true }),
  ]);

  if (classResult.error || !classResult.data) notFound();

  const item = classResult.data as ClassRecord;
  const stages = (stagesResult.data ?? []) as StageOption[];

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="الفصول"
        title={`تعديل: ${item.name_ar}`}
        description="حدّث بيانات الفصل أو غيّر المرحلة التابعة له."
      />
      <div className="mt-6">
        <ClassForm action={updateClassAction} initial={item} stages={stages} />
      </div>
    </section>
  );
}
