import type { Metadata } from 'next';

import { PageHeader } from '@/components/admin/page-header';
import { OccasionForm } from '@/components/admin/occasion-form';
import { createOccasionAction } from '@/lib/actions/occasions';
import { requireAdminPage } from '@/lib/auth/admin';

export const metadata: Metadata = {
  title: 'إضافة مناسبة | ألحان',
};

export default async function NewOccasionPage() {
  await requireAdminPage();

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المناسبات"
        title="إضافة مناسبة"
        description="أدخل اسم المناسبة ونوعها وترتيب ظهورها."
      />
      <div className="mt-6">
        <OccasionForm action={createOccasionAction} />
      </div>
    </section>
  );
}
