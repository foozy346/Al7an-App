'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  CalendarDays,
  GraduationCap,
  LayoutDashboard,
  Layers,
  Music2,
} from 'lucide-react';

const items = [
  { href: '/dashboard', label: 'الرئيسية', icon: LayoutDashboard },
  { href: '/dashboard/stages', label: 'المراحل', icon: Layers },
  { href: '/dashboard/classes', label: 'الفصول', icon: GraduationCap },
  { href: '/dashboard/occasions', label: 'المناسبات', icon: CalendarDays },
  { href: '/dashboard/hymns', label: 'الألحان', icon: Music2 },
];

export function AdminNav() {
  const pathname = usePathname();

  return (
    <nav className="mt-6 flex gap-2 overflow-x-auto pb-1" aria-label="أقسام لوحة الإدارة">
      {items.map((item) => {
        const Icon = item.icon;
        const active =
          item.href === '/dashboard'
            ? pathname === '/dashboard'
            : pathname.startsWith(item.href);

        return (
          <Link
            key={item.href}
            href={item.href}
            aria-current={active ? 'page' : undefined}
            className={`inline-flex shrink-0 items-center gap-2 rounded-full px-4 py-2 text-xs font-bold transition ${
              active
                ? 'bg-gold text-[#3b2b07]'
                : 'border border-white/15 bg-white/10 text-white/80 hover:bg-white/15 hover:text-white'
            }`}
          >
            <Icon aria-hidden="true" className="size-3.5" />
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}
