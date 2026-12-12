import type { Metadata } from 'next';
import { notFound } from 'next/navigation';

import { PageHeader } from '@/components/admin/page-header';
import { HymnForm } from '@/components/admin/hymn-form';
import { updateHymnAction } from '@/lib/actions/hymns';
import { requireAdminPage } from '@/lib/auth/admin';
import type { HymnRecord, OccasionRecord, StageOption } from '@/lib/types/content';

export const metadata: Metadata = {
  title: 'تعديل لحن | ألحان',
};

export default async function EditHymnPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const { supabase } = await requireAdminPage();

  const [hymnResult, stagesResult, occasionsResult] = await Promise.all([
    supabase
      .from('hymns')
      .select(
        'id, title, stage_id, occasion_id, audio_path, coptic_text, transliteration, arabic_text, sort_order, is_published',
      )
      .eq('id', id)
      .maybeSingle(),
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

  if (hymnResult.error || !hymnResult.data) notFound();

  const hymn = hymnResult.data as HymnRecord;
  const stages = (stagesResult.data ?? []) as StageOption[];
  const occasions = (occasionsResult.data ?? []) as Pick<OccasionRecord, 'id' | 'name'>[];

  let audioUrl: string | null = null;
  if (hymn.audio_path) {
    const { data } = await supabase.storage
      .from('hymn-audio')
      .createSignedUrl(hymn.audio_path, 60 * 60);
    audioUrl = data?.signedUrl ?? null;
  }

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="الألحان"
        title={`تعديل: ${hymn.title}`}
        description="حدّث النصوص أو استبدل التسجيل الصوتي. التغييرات تُحفظ عند الضغط على حفظ التعديلات."
      />
      <div className="mt-6">
        <HymnForm
          action={updateHymnAction}
          initial={hymn}
          stages={stages}
          occasions={occasions}
          initialAudioUrl={audioUrl}
        />
      </div>
    </section>
  );
}
