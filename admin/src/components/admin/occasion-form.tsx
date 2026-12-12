'use client';

import { useEffect } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { FieldError, FlashMessage } from '@/components/admin/flash-message';
import { SubmitButton } from '@/components/admin/submit-button';
import { initialActionState, type ActionState } from '@/lib/actions/state';
import type { OccasionRecord } from '@/lib/types/content';

const OCCASION_TYPES: Array<{ value: OccasionRecord['type']; label: string }> = [
  { value: 'annual', label: 'سنوية' },
  { value: 'fasting', label: 'صيام' },
  { value: 'joyful', label: 'فرح' },
  { value: 'holy_week', label: 'أسبوع الآلام' },
  { value: 'feast', label: 'عيد' },
];

export function OccasionForm({
  action,
  initial,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  initial?: OccasionRecord;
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
          <label className="field-label" htmlFor="name">
            اسم المناسبة
          </label>
          <input
            id="name"
            name="name"
            className="field-input"
            defaultValue={initial?.name ?? ''}
            required
          />
          <FieldError messages={state.fieldErrors?.name} />
        </div>
        <div>
          <label className="field-label" htmlFor="type">
            نوع المناسبة
          </label>
          <select
            id="type"
            name="type"
            className="field-input"
            defaultValue={initial?.type ?? 'annual'}
          >
            {OCCASION_TYPES.map((type) => (
              <option key={type.value} value={type.value}>
                {type.label}
              </option>
            ))}
          </select>
          <FieldError messages={state.fieldErrors?.type} />
        </div>
      </div>

      <div className="max-w-xs">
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

      <div className="flex flex-col gap-3 border-t border-[#efe4d4] pt-5 sm:flex-row">
        <SubmitButton label={initial ? 'حفظ التعديلات' : 'إضافة المناسبة'} />
        <button type="button" className="btn-outline" onClick={() => router.back()}>
          إلغاء
        </button>
      </div>
    </form>
  );
}
