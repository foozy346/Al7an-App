import type { Metadata } from 'next';

import './globals.css';

export const metadata: Metadata = {
  title: 'ألحان | لوحة الإدارة',
  description: 'لوحة إدارة مدرسة الشمامسة بكنيسة مارجرجس الروماني - نزلة حنا.',
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ar" dir="rtl">
      <body className="min-h-dvh antialiased">{children}</body>
    </html>
  );
}
