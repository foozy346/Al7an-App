import type { Metadata } from 'next';

import { PageHeader } from '@/components/admin/page-header';
import { StageForm } from '@/components/admin/stage-form';
import { createStageAction } from '@/lib/actions/stages';
import { requireAdminPage } from '@/lib/auth/admin';

export const metadata: Metadata = {
  title: 'إضافة مرحلة | ألحان',
};

export default async function NewStagePage() {
  await requireAdminPage();

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المراحل"
        title="إضافة مرحلة"
        description="أدخل اسم المرحلة وترتيب عرضها. يمكنك تعديلها لاحقاً في أي وقت."
      />
      <div className="mt-6">
        <StageForm action={createStageAction} />
      </div>
    </section>
  );
}
