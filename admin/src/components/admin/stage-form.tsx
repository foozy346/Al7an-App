'use client';

import { useEffect } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { FieldError, FlashMessage } from '@/components/admin/flash-message';
import { SubmitButton } from '@/components/admin/submit-button';
import { initialActionState, type ActionState } from '@/lib/actions/state';
import type { StageRecord } from '@/lib/types/content';

export function StageForm({
  action,
  initial,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  initial?: StageRecord;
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
          <label className="field-label" htmlFor="name_ar">
            اسم المرحلة بالعربية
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

      <div className="grid gap-5 sm:grid-cols-2">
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
            name="is_active"
            defaultChecked={initial?.is_active ?? true}
            className="size-4 accent-navy"
          />
          المرحلة نشطة
        </label>
      </div>

      <div className="flex flex-col gap-3 border-t border-[#efe4d4] pt-5 sm:flex-row">
        <SubmitButton label={initial ? 'حفظ التعديلات' : 'إضافة المرحلة'} />
        <button type="button" className="btn-outline" onClick={() => router.back()}>
          إلغاء
        </button>
      </div>
    </form>
  );
}
