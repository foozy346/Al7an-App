import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { PageHeader } from '@/components/admin/page-header';
import { OccasionForm } from '@/components/admin/occasion-form';
import { updateOccasionAction } from '@/lib/actions/occasions';
import { requireAdminPage } from '@/lib/auth/admin';
import type { OccasionRecord } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'تعديل مناسبة | ألحان',
};

export default async function EditOccasionPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const { supabase } = await requireAdminPage();

  const { data, error } = await supabase
    .from('occasions')
    .select('id, name, type, sort_order')
    .eq('id', id)
    .maybeSingle();

  if (error || !data) notFound();

  const occasion = data as OccasionRecord;

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المناسبات"
        title={`تعديل: ${occasion.name}`}
        description="عدّل اسم المناسبة أو نوعها أو ترتيبها."
      />
      <div className="mt-6">
        <OccasionForm action={updateOccasionAction} initial={occasion} />
      </div>
    </section>
  );
}
