'use client';

import { useEffect } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { FieldError, FlashMessage } from '@/components/admin/flash-message';
import { SubmitButton } from '@/components/admin/submit-button';
import { initialActionState, type ActionState } from '@/lib/actions/state';
import type { ClassRecord, StageOption } from '@/lib/types/content';

const DAYS = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];

export function ClassForm({
  action,
  initial,
  stages,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  initial?: ClassRecord;
  stages: StageOption[];
}) {
  const router = useRouter();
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

      <div className="grid gap-5 sm:grid-cols-2">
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
          <label className="field-label" htmlFor="name_ar">
            اسم الفصل بالعربية
          </label>
          <input
            id="name_ar"
            name="name_ar"
            className="field-input"
            defaultValue={initial?.name_ar ?? ''}
            required
          />
          <FieldError messages={state.fieldErrors?.name_ar} />
        </div>
        <div>
          <label className="field-label" htmlFor="name_en">
            الاسم بالإنجليزية (اختياري)
          </label>
          <input
            id="name_en"
            name="name_en"
            dir="ltr"
            className="field-input text-left"
            defaultValue={initial?.name_en ?? ''}
          />
          <FieldError messages={state.fieldErrors?.name_en} />
        </div>
        <div>
          <label className="field-label" htmlFor="teacher_name">
            اسم المعلم (اختياري)
          </label>
          <input
            id="teacher_name"
            name="teacher_name"
            className="field-input"
            defaultValue={initial?.teacher_name ?? ''}
          />
          <FieldError messages={state.fieldErrors?.teacher_name} />
        </div>
      </div>

      <div>
        <label className="field-label" htmlFor="description">
          الوصف (اختياري)
        </label>
        <textarea
          id="description"
          name="description"
          className="field-input min-h-28"
          defaultValue={initial?.description ?? ''}
        />
        <FieldError messages={state.fieldErrors?.description} />
      </div>

      <div className="grid gap-5 sm:grid-cols-3">
        <div>
          <label className="field-label" htmlFor="day_of_week">
            يوم الحصة
          </label>
          <select
            id="day_of_week"
            name="day_of_week"
            className="field-input"
            defaultValue={initial?.day_of_week ?? ''}
          >
            <option value="">بدون يوم محدد</option>
            {DAYS.map((day, index) => (
              <option key={day} value={index}>
                {day}
              </option>
            ))}
          </select>
          <FieldError messages={state.fieldErrors?.day_of_week} />
        </div>
        <div>
          <label className="field-label" htmlFor="starts_at">
            وقت البداية
          </label>
          <input
            id="starts_at"
            name="starts_at"
            type="time"
            dir="ltr"
            className="field-input text-left"
            defaultValue={initial?.starts_at?.slice(0, 5) ?? ''}
          />
          <FieldError messages={state.fieldErrors?.starts_at} />
        </div>
        <div>
          <label className="field-label" htmlFor="duration_minutes">
            المدة بالدقائق
          </label>
          <input
            id="duration_minutes"
            name="duration_minutes"
            type="number"
            min={1}
            max={600}
            className="field-input text-left"
            defaultValue={initial?.duration_minutes ?? ''}
          />
          <FieldError messages={state.fieldErrors?.duration_minutes} />
        </div>
      </div>

      <label className="flex items-center gap-3 rounded-2xl border border-[#efe4d4] bg-[#fffcf7] px-4 py-3 text-sm font-bold text-ink">
        <input
          type="checkbox"
          name="is_active"
          defaultChecked={initial?.is_active ?? true}
          className="size-4 accent-navy"
        />
        الفصل نشط
      </label>

      <div className="flex flex-col gap-3 border-t border-[#efe4d4] pt-5 sm:flex-row">
        <SubmitButton label={initial ? 'حفظ التعديلات' : 'إضافة الفصل'} />
        <button type="button" className="btn-outline" onClick={() => router.back()}>
          إلغاء
        </button>
      </div>
    </form>
  );
}
