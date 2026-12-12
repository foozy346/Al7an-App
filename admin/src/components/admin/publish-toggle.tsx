'use client';

import { useEffect } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { initialActionState, type ActionState } from '@/lib/actions/state';

export function PublishToggle({
  action,
  id,
  isPublished,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  id: string;
  isPublished: boolean;
}) {
  const router = useRouter();
  const [state, formAction, pending] = useActionState(action, initialActionState);

  useEffect(() => {
    if (state.status === 'success') {
      router.refresh();
    }
  }, [state, router]);

  return (
    <form action={formAction} className="inline-flex flex-col items-start gap-1">
      <input type="hidden" name="id" value={id} />
      <input type="hidden" name="is_published" value={isPublished ? 'false' : 'true'} />
      <button
        type="submit"
        className={`rounded-full border px-3 py-1.5 text-xs font-bold transition disabled:opacity-60 ${
          isPublished
            ? 'border-amber-200 bg-amber-50 text-amber-800 hover:bg-amber-100'
            : 'border-emerald-200 bg-emerald-50 text-emerald-800 hover:bg-emerald-100'
        }`}
        disabled={pending}
      >
        {pending ? 'جارٍ التحديث...' : isPublished ? 'إخفاء' : 'نشر'}
      </button>
      {state.status === 'error' && state.message ? (
        <p role="alert" className="max-w-xs text-xs font-medium text-red-600">
          {state.message}
        </p>
      ) : null}
    </form>
  );
}
