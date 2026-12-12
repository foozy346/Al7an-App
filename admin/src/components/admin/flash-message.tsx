import type { ActionState } from '@/lib/actions/state';

export function FlashMessage({ state }: { state: ActionState }) {
  if (state.status === 'idle' || !state.message) return null;

  const isError = state.status === 'error';

  return (
    <p
      role={isError ? 'alert' : 'status'}
      className={`rounded-2xl border px-4 py-3 text-sm font-medium leading-6 ${
        isError
          ? 'border-red-200 bg-red-50 text-red-700'
          : 'border-emerald-200 bg-emerald-50 text-emerald-700'
      }`}
    >
      {state.message}
    </p>
  );
}

export function FieldError({ messages }: { messages?: string[] }) {
  if (!messages?.length) return null;
  return <p className="mt-1 text-xs font-medium text-red-600">{messages[0]}</p>;
}
