import { Church, LogOut, ShieldCheck } from 'lucide-react';

import { AdminNav } from '@/components/admin/admin-nav';
import { requireAdminPage } from '@/lib/auth/admin';

export default async function DashboardLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  const admin = await requireAdminPage();
  const displayName = admin.profile.full_name?.trim() || admin.profile.email;

  return (
    <div className="min-h-dvh bg-cream">
      <header className="bg-brand-gradient pb-12 text-white">
        <div className="mx-auto max-w-6xl px-5 pt-6 sm:px-8">
          <nav className="flex items-center justify-between gap-4">
            <div className="flex items-center gap-3">
              <span className="flex size-11 items-center justify-center rounded-full border border-gold/50 bg-white/10">
                <Church aria-hidden="true" className="size-5 text-gold" />
              </span>
              <div>
                <p className="text-sm font-extrabold leading-4">كنيسة مارجرجس الروماني</p>
                <p className="mt-1 text-[11px] font-medium text-white/65">
                  مدرسة الشمامسة - نزلة حنا
                </p>
              </div>
            </div>

            <div className="flex items-center gap-3">
              <span className="hidden items-center gap-2 rounded-full border border-gold/30 bg-gold/15 px-3 py-1.5 text-[11px] font-bold text-gold sm:inline-flex">
                <ShieldCheck aria-hidden="true" className="size-3.5" />
                {displayName}
              </span>
              <form action="/auth/signout" method="post">
                <button
                  type="submit"
                  className="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-4 py-2 text-xs font-bold text-white transition hover:bg-white/20"
                >
                  <LogOut aria-hidden="true" className="size-4" />
                  تسجيل الخروج
                </button>
              </form>
            </div>
          </nav>

          <div className="mt-8 max-w-2xl">
            <p className="text-sm font-bold text-gold">لوحة الإدارة</p>
            <h1 className="mt-2 text-3xl font-extrabold leading-tight sm:text-4xl">
              إدارة محتوى الألحان
            </h1>
            <p className="mt-3 text-sm leading-7 text-white/70">
              أضف المراحل والفصول والمناسبات، وحرّر نصوص الألحان الثلاثة مع التسجيلات
              الصوتية.
            </p>
          </div>

          <AdminNav />
        </div>
      </header>

      <main className="mx-auto -mt-8 max-w-6xl px-5 pb-16 sm:px-8">{children}</main>
    </div>
  );
}
