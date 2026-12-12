import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { PageHeader } from '@/components/admin/page-header';
import { StageForm } from '@/components/admin/stage-form';
import { updateStageAction } from '@/lib/actions/stages';
import { requireAdminPage } from '@/lib/auth/admin';
import type { StageRecord } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'تعديل مرحلة | ألحان',
};

export default async function EditStagePage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const { supabase } = await requireAdminPage();

  const { data, error } = await supabase
    .from('stages')
    .select('id, name_ar, name_en, description, sort_order, is_active')
    .eq('id', id)
    .maybeSingle();

  if (error || !data) notFound();

  const stage = data as StageRecord;

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المراحل"
        title={`تعديل: ${stage.name_ar}`}
        description="عدّل بيانات المرحلة ثم احفظ التعديلات."
      />
      <div className="mt-6">
        <StageForm action={updateStageAction} initial={stage} />
      </div>
    </section>
  );
}
