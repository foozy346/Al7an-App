'use client';

import { useFormStatus } from 'react-dom';

export function SubmitButton({
  label,
  pendingLabel = 'جارٍ الحفظ...',
  disabled = false,
}: {
  label: string;
  pendingLabel?: string;
  disabled?: boolean;
}) {
  const { pending } = useFormStatus();

  return (
    <button
      type="submit"
      className="btn-primary sm:w-auto"
      disabled={pending || disabled}
    >
      {pending ? (
        <>
          <span
            aria-hidden="true"
            className="size-4 animate-spin rounded-full border-2 border-white/40 border-t-white"
          />
          {pendingLabel}
        </>
      ) : (
        label
      )}
    </button>
  );
}
