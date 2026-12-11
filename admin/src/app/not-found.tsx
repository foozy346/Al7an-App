import Link from 'next/link';
import { Church, Compass } from 'lucide-react';

export default function NotFound() {
  return (
    <main className="flex min-h-dvh items-center justify-center bg-cream px-5 py-12">
      <div className="w-full max-w-lg rounded-[2rem] border border-[#e9dccb] bg-white p-8 text-center shadow-soft sm:p-10">
        <span className="mx-auto flex size-16 items-center justify-center rounded-full bg-gold/15">
          <Compass aria-hidden="true" className="size-8 text-[#8a6420]" />
        </span>
        <p className="mt-6 text-sm font-bold text-gold">خطأ 404</p>
        <h1 className="mt-2 text-2xl font-extrabold text-ink">الصفحة غير موجودة</h1>
        <p className="mt-4 text-sm leading-7 text-[#6b6252]">
          قد يكون الرابط قديماً أو تم نقل الصفحة. يمكنك العودة إلى لوحة الإدارة.
        </p>
        <Link
          href="/"
          className="mt-8 inline-flex items-center justify-center gap-2 rounded-2xl bg-navy px-5 py-3 text-sm font-bold text-white transition hover:bg-navy-bright"
        >
          <Church aria-hidden="true" className="size-4 text-gold" />
          العودة إلى البداية
        </Link>
      </div>
    </main>
  );
}
