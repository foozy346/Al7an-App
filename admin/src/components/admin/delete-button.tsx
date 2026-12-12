'use client';

import { useEffect } from 'react';
import { useActionState } from 'react';
import { useRouter } from 'next/navigation';

import { initialActionState, type ActionState } from '@/lib/actions/state';

export function DeleteButton({
  action,
  id,
  entityLabel,
  confirmMessage,
}: {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  id: string;
  entityLabel: string;
  confirmMessage: string;
}) {
  const router = useRouter();
  const [state, formAction, pending] = useActionState(action, initialActionState);

  useEffect(() => {
    if (state.status === 'success') {
      router.refresh();
    }
  }, [state, router]);

  return (
    <form
      action={formAction}
      onSubmit={(event) => {
        if (!window.confirm(confirmMessage)) {
          event.preventDefault();
        }
      }}
      className="inline-flex flex-col items-start gap-1"
    >
      <input type="hidden" name="id" value={id} />
      <button
        type="submit"
        className="rounded-full border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-bold text-red-700 transition hover:bg-red-100 disabled:opacity-60"
        disabled={pending}
      >
        {pending ? 'جارٍ الحذف...' : `حذف ${entityLabel}`}
      </button>
      {state.status === 'error' && state.message ? (
        <p role="alert" className="max-w-xs text-xs font-medium text-red-600">
          {state.message}
        </p>
      ) : null}
    </form>
  );
}
