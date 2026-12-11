'use client';

import { RotateCcw, TriangleAlert } from 'lucide-react';

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  return (
    <main className="flex min-h-dvh items-center justify-center bg-cream px-5 py-12">
      <div className="w-full max-w-lg rounded-[2rem] border border-[#e9dccb] bg-white p-8 text-center shadow-soft sm:p-10">
        <span className="mx-auto flex size-16 items-center justify-center rounded-full bg-red-50">
          <TriangleAlert aria-hidden="true" className="size-8 text-red-600" />
        </span>
        <h1 className="mt-6 text-2xl font-extrabold text-ink">حدث خطأ غير متوقع</h1>
        <p className="mt-4 text-sm leading-7 text-[#6b6252]">
          تعذر تحميل هذه الصفحة. حاول مرة أخرى، وإذا استمرت المشكلة تواصل مع مسؤول النظام.
        </p>
        {error.digest ? (
          <p className="mt-3 text-xs font-medium text-[#9b927f]" dir="ltr">
            {error.digest}
          </p>
        ) : null}
        <button type="button" onClick={reset} className="btn-primary mt-8">
          <RotateCcw aria-hidden="true" className="size-4" />
          إعادة المحاولة
        </button>
      </div>
    </main>
  );
}
