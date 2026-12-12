'use client';

import { useEffect, useState } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { AudioUploadField } from '@/components/admin/audio-upload-field';
import { FieldError, FlashMessage } from '@/components/admin/flash-message';
import { SubmitButton } from '@/components/admin/submit-button';
import { initialActionState, type ActionState } from '@/lib/actions/state';
import type { HymnRecord, OccasionRecord, StageOption } from '@/lib/types/content';

export function HymnForm({
  action,
  initial,
  stages,
  occasions,
  initialAudioUrl,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  initial?: HymnRecord;
  stages: StageOption[];
  occasions: Pick<OccasionRecord, 'id' | 'name'>[];
  initialAudioUrl?: string | null;
}) {
  const router = useRouter();
  const [isUploading, setIsUploading] = useState(false);
  const [state, formAction] = useActionState(action, initialActionState);

  useEffect(() => {
    if (state.status === 'success' && state.redirectTo) {
      router.push(state.redirectTo);
    }
  }, [state, router]);

  return (
    <form action={formAction} className="space-y-6">
      {initial ? <input type="hidden" name="id" value={initial.id} /> : null}
      <FlashMessage state={state} />

      <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
        <div className="sm:col-span-2">
          <label className="field-label" htmlFor="title">
            عنوان اللحن
          </label>
          <input
            id="title"
            name="title"
            className="field-input"
            defaultValue={initial?.title ?? ''}
            required
          />
          <FieldError messages={state.fieldErrors?.title} />
        </div>
        <div>
          <label className="field-label" htmlFor="stage_id">
            المرحلة
          </label>
          <select
            id="stage_id"
            name="stage_id"
            className="field-input"
            defaultValue={initial?.stage_id ?? ''}
            required
          >
            <option value="" disabled>
              اختر المرحلة
            </option>
            {stages.map((stage) => (
              <option key={stage.id} value={stage.id}>
                {stage.name_ar}
              </option>
            ))}
          </select>
          <FieldError messages={state.fieldErrors?.stage_id} />
        </div>
        <div>
          <label className="field-label" htmlFor="occasion_id">
            المناسبة (اختياري)
          </label>
          <select
            id="occasion_id"
            name="occasion_id"
            className="field-input"
            defaultValue={initial?.occasion_id ?? ''}
          >
            <option value="">بدون مناسبة</option>
            {occasions.map((occasion) => (
              <option key={occasion.id} value={occasion.id}>
                {occasion.name}
              </option>
            ))}
          </select>
          <FieldError messages={state.fieldErrors?.occasion_id} />
        </div>
      </div>

      <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
        <div>
          <label className="field-label" htmlFor="sort_order">
            ترتيب العرض
          </label>
          <input
            id="sort_order"
            name="sort_order"
            type="number"
            min={0}
            className="field-input text-left"
            defaultValue={initial?.sort_order ?? 0}
          />
          <FieldError messages={state.fieldErrors?.sort_order} />
        </div>
        <label className="flex items-center gap-3 self-end rounded-2xl border border-[#efe4d4] bg-[#fffcf7] px-4 py-3 text-sm font-bold text-ink">
          <input
            type="checkbox"
            name="is_published"
            defaultChecked={initial?.is_published ?? false}
            className="size-4 accent-navy"
          />
          نشر اللحن للمستخدمين
        </label>
      </div>

      <section>
        <div className="flex flex-wrap items-end justify-between gap-2">
          <div>
            <h3 className="text-lg font-extrabold text-ink">النصوص الثلاثة</h3>
            <p className="mt-1 text-xs leading-6 text-[#7b705c]">
              القبطي والنقل الحرفي من اليسار إلى اليمين، والعربي من اليمين إلى اليسار.
              مطلوب نص واحد على الأقل.
            </p>
          </div>
          <span className="rounded-full bg-sand px-3 py-1 text-[11px] font-bold text-[#7b5a24]">
            خط قبطي: Noto Sans Coptic
          </span>
        </div>

        <div className="mt-4 grid gap-4 lg:grid-cols-3">
          <div>
            <label className="field-label" htmlFor="coptic_text">
              النص القبطي
            </label>
            <textarea
              id="coptic_text"
              name="coptic_text"
              dir="ltr"
              lang="cop"
              className="field-input min-h-64 text-left font-coptic leading-8"
              defaultValue={initial?.coptic_text ?? ''}
              placeholder="Ⲡⲉⲛⲟⲩⲧ..."
            />
            <FieldError messages={state.fieldErrors?.coptic_text} />
          </div>
          <div>
            <label className="field-label" htmlFor="transliteration">
              النقل الحرفي (Transliteration)
            </label>
            <textarea
              id="transliteration"
              name="transliteration"
              dir="ltr"
              lang="en"
              className="field-input min-h-64 text-left leading-8"
              defaultValue={initial?.transliteration ?? ''}
              placeholder="Penouth..."
            />
            <FieldError messages={state.fieldErrors?.transliteration} />
          </div>
          <div>
            <label className="field-label" htmlFor="arabic_text">
              النص العربي
            </label>
            <textarea
              id="arabic_text"
              name="arabic_text"
              dir="rtl"
              lang="ar"
              className="field-input min-h-64 text-right leading-8"
              defaultValue={initial?.arabic_text ?? ''}
              placeholder="النص العربي..."
            />
            <FieldError messages={state.fieldErrors?.arabic_text} />
          </div>
        </div>
      </section>

      <AudioUploadField
        initialPath={initial?.audio_path}
        initialUrl={initialAudioUrl}
        onUploadingChange={setIsUploading}
      />

      <div className="flex flex-col gap-3 border-t border-[#efe4d4] pt-5 sm:flex-row">
        <SubmitButton
          label={initial ? 'حفظ التعديلات' : 'إضافة اللحن'}
          disabled={isUploading}
        />
        <button type="button" className="btn-outline" onClick={() => router.back()}>
          إلغاء
        </button>
        {isUploading ? (
          <p className="self-center text-xs font-bold text-amber-700">
            انتظر حتى ينتهي رفع الملف الصوتي.
          </p>
        ) : null}
      </div>
    </form>
  );
}
