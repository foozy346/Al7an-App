import { Church, GraduationCap, ShieldCheck } from 'lucide-react';

import { SignInForm } from '@/components/sign-in-form';

export default function LoginPage() {
  return (
    <main className="relative min-h-dvh overflow-hidden bg-cream">
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-x-0 top-0 h-72 bg-gradient-to-b from-sand/70 to-transparent"
      />
      <div className="relative mx-auto flex min-h-dvh max-w-6xl flex-col justify-center px-5 py-10 sm:px-8">
        <div className="grid overflow-hidden rounded-[2rem] border border-[#e9dccb] bg-white shadow-soft lg:grid-cols-2">
          <section className="relative hidden overflow-hidden bg-brand-gradient p-10 text-white lg:flex lg:flex-col lg:justify-between">
            <div
              aria-hidden="true"
              className="absolute -left-16 -top-20 size-64 rounded-full border border-white/10"
            />
            <div
              aria-hidden="true"
              className="absolute -bottom-24 -right-16 size-72 rounded-full border border-gold/25"
            />

            <div className="relative">
              <div className="flex items-center gap-3">
                <span className="flex size-12 items-center justify-center rounded-full border border-gold/50 bg-white/10">
                  <Church aria-hidden="true" className="size-6 text-gold" />
                </span>
                <div>
                  <p className="text-base font-extrabold leading-5">
                    كنيسة مارجرجس الروماني
                  </p>
                  <p className="mt-1 text-xs font-medium text-white/70">
                    مدرسة الشمامسة - نزلة حنا
                  </p>
                </div>
              </div>

              <h1 className="mt-14 text-4xl font-extrabold leading-tight">
                لوحة إدارة
                <span className="mt-2 block text-gold">مدرسة الشمامسة</span>
              </h1>
              <p className="mt-5 max-w-sm text-sm leading-7 text-white/75">
                متابعة المراحل والفصول والحسابات في مكان واحد، لخدمة أكثر تنظيماً وتعليماً
                أفضل لأبناء الكنيسة.
              </p>
            </div>

            <ul className="relative mt-12 space-y-4 text-sm font-medium text-white/85">
              <li className="flex items-center gap-3">
                <ShieldCheck aria-hidden="true" className="size-5 text-gold" />
                صلاحيات واضحة ومحمية لكل حساب
              </li>
              <li className="flex items-center gap-3">
                <GraduationCap aria-hidden="true" className="size-5 text-gold" />
                إدارة المراحل والفصول الدراسية
              </li>
            </ul>
          </section>

          <section className="p-6 sm:p-10 lg:p-12">
            <div className="mx-auto w-full max-w-md">
              <div className="mb-8 text-center lg:text-right">
                <span className="mx-auto flex size-14 items-center justify-center rounded-2xl bg-navy text-gold shadow-card lg:mx-0">
                  <Church aria-hidden="true" className="size-7" />
                </span>
                <p className="mt-5 text-sm font-bold text-gold">أهلاً بك في ألحان</p>
                <h2 className="mt-2 text-3xl font-extrabold text-ink">تسجيل الدخول</h2>
                <p className="mt-3 text-sm leading-7 text-[#6b6252]">
                  سجّل دخولك بحساب مسؤول الخدمة للوصول إلى لوحة الإدارة.
                </p>
              </div>

              <SignInForm />
            </div>
          </section>
        </div>

        <p className="mt-6 text-center text-xs font-medium text-[#8a7f6b]">
          خدمة .. تعليم .. متابعة
        </p>
      </div>
    </main>
  );
}
