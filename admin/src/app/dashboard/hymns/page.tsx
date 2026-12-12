import type { Metadata } from 'next';
import Link from 'next/link';
import { ChevronLeft, ChevronRight, Music2, Plus, Search } from 'lucide-react';

import { DeleteButton } from '@/components/admin/delete-button';
import { PageHeader, PrimaryLink } from '@/components/admin/page-header';
import { PublishToggle } from '@/components/admin/publish-toggle';
import { deleteHymnAction, toggleHymnPublishedAction } from '@/lib/actions/hymns';
import { requireAdminPage } from '@/lib/auth/admin';
import type { OccasionRecord, StageOption } from '@/lib/types/content';
import { buildHymnsHref, parseHymnFilters } from '@/lib/validation/content';

export const metadata: Metadata = {
  title: 'الألحان | ألحان',
};

const PAGE_SIZE = 10;

type HymnListRow = {
  id: string;
  title: string;
  is_published: boolean;
  audio_path: string | null;
  sort_order: number;
  stage: { name_ar: string } | null;
  occasion: { name: string } | null;
};

export default async function HymnsPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const filters = parseHymnFilters(await searchParams);
  const { supabase } = await requireAdminPage();

  const from = (filters.page - 1) * PAGE_SIZE;
  let query = supabase
    .from('hymns')
    .select(
      'id, title, is_published, audio_path, sort_order, stage:stages(name_ar), occasion:occasions(name)',
      { count: 'exact' },
    );

  if (filters.q) query = query.ilike('title', `%${filters.q}%`);
  if (filters.stage_id) query = query.eq('stage_id', filters.stage_id);
  if (filters.occasion_id) query = query.eq('occasion_id', filters.occasion_id);

  const [hymnsResult, stagesResult, occasionsResult] = await Promise.all([
    query
      .order('sort_order', { ascending: true })
      .order('title', { ascending: true })
      .range(from, from + PAGE_SIZE - 1),
    supabase
      .from('stages')
      .select('id, name_ar')
      .order('sort_order', { ascending: true })
      .order('name_ar', { ascending: true }),
    supabase
      .from('occasions')
      .select('id, name')
      .order('sort_order', { ascending: true })
      .order('name', { ascending: true }),
  ]);

  const hymns = (hymnsResult.data ?? []) as unknown as HymnListRow[];
  const total = hymnsResult.count ?? 0;
  const pageCount = Math.max(1, Math.ceil(total / PAGE_SIZE));
  const stages = (stagesResult.data ?? []) as StageOption[];
  const occasions = (occasionsResult.data ?? []) as Pick<OccasionRecord, 'id' | 'name'>[];
  const hasFilters = Boolean(filters.q || filters.stage_id || filters.occasion_id);
  const firstShown = total === 0 ? 0 : from + 1;
  const lastShown = Math.min(from + hymns.length, total);

  return (
    <section className="card-surface p-6 sm:p-8">
      <PageHeader
        eyebrow="المحتوى"
        title="الألحان"
        description="ابحث في الألحان، صفِّ حسب المرحلة أو المناسبة، وبدّل حالة النشر. النشر مطلوب ليظهر اللحن لتطبيق الجوال."
        action={
          <PrimaryLink href="/dashboard/hymns/new">
            <Plus aria-hidden="true" className="size-4" />
            إضافة لحن
          </PrimaryLink>
        }
      />

      <form
        method="get"
        className="mt-6 grid gap-3 rounded-2xl border border-[#efe4d4] bg-[#fffcf7] p-4 md:grid-cols-[minmax(0,1.4fr)_minmax(0,1fr)_minmax(0,1fr)_auto]"
      >
        <div>
          <label className="field-label text-xs" htmlFor="q">
            البحث بالعنوان
          </label>
          <div className="relative">
            <Search
              aria-hidden="true"
              className="pointer-events-none absolute inset-y-0 start-3 my-auto size-4 text-[#9b927f]"
            />
            <input
              id="q"
              name="q"
              defaultValue={filters.q}
              placeholder="اكتب عنوان اللحن..."
              className="field-input ps-10"
            />
          </div>
        </div>
        <div>
          <label className="field-label text-xs" htmlFor="stage_id">
            المرحلة
          </label>
          <select
            id="stage_id"
            name="stage_id"
            defaultValue={filters.stage_id}
            className="field-input"
          >
            <option value="">كل المراحل</option>
            {stages.map((stage) => (
              <option key={stage.id} value={stage.id}>
                {stage.name_ar}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="field-label text-xs" htmlFor="occasion_id">
            المناسبة
          </label>
          <select
            id="occasion_id"
            name="occasion_id"
            defaultValue={filters.occasion_id}
            className="field-input"
          >
            <option value="">كل المناسبات</option>
            {occasions.map((occasion) => (
              <option key={occasion.id} value={occasion.id}>
                {occasion.name}
              </option>
            ))}
          </select>
        </div>
        <div className="flex items-end gap-2">
          <button
            type="submit"
            className="inline-flex items-center justify-center rounded-2xl bg-navy px-4 py-3 text-sm font-bold text-white transition hover:bg-navy-bright"
          >
            تصفية
          </button>
          {hasFilters ? (
            <Link
              href="/dashboard/hymns"
              className="inline-flex items-center justify-center rounded-2xl border border-[#e3d4c0] bg-white px-4 py-3 text-sm font-bold text-ink"
            >
              مسح
            </Link>
          ) : null}
        </div>
      </form>

      {hymnsResult.error ? (
        <p
          role="alert"
          className="mt-4 rounded-2xl bg-red-50 px-4 py-3 text-sm text-red-700"
        >
          تعذر تحميل الألحان: {hymnsResult.error.message}
        </p>
      ) : null}

      {hymns.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-[#d8c6ae] bg-[#fffcf7] p-8 text-center">
          <Music2 aria-hidden="true" className="mx-auto size-8 text-[#c9a24a]" />
          <p className="mt-3 text-sm font-bold text-ink">
            {hasFilters ? 'لا توجد ألحان مطابقة للتصفية.' : 'لا توجد ألحان بعد.'}
          </p>
          <p className="mt-1 text-xs text-[#7b705c]">
            {hasFilters
              ? 'جرّب تعديل البحث أو مسح عوامل التصفية.'
              : 'أضف أول لحن مع النصوص الثلاثة والتسجيل الصوتي.'}
          </p>
          {!hasFilters ? (
            <Link
              href="/dashboard/hymns/new"
              className="mt-4 inline-flex items-center gap-2 rounded-2xl bg-navy px-4 py-2.5 text-sm font-bold text-white"
            >
              <Plus aria-hidden="true" className="size-4" />
              إضافة لحن
            </Link>
          ) : null}
        </div>
      ) : (
        <div className="mt-6 overflow-x-auto rounded-2xl border border-[#efe4d4]">
          <table className="w-full min-w-[860px] border-collapse text-right text-sm">
            <thead className="bg-[#fffcf7] text-xs text-[#7b705c]">
              <tr>
                <th className="px-4 py-3 font-bold">اللحن</th>
                <th className="px-4 py-3 font-bold">المرحلة</th>
                <th className="px-4 py-3 font-bold">المناسبة</th>
                <th className="px-4 py-3 font-bold">الصوت</th>
                <th className="px-4 py-3 font-bold">الترتيب</th>
                <th className="px-4 py-3 font-bold">النشر</th>
                <th className="px-4 py-3 font-bold">إجراءات</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#f1e7da] bg-white">
              {hymns.map((hymn) => (
                <tr key={hymn.id}>
                  <td className="px-4 py-3 font-extrabold text-ink">{hymn.title}</td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {hymn.stage?.name_ar ?? '—'}
                  </td>
                  <td className="px-4 py-3 text-xs text-[#7b705c]">
                    {hymn.occasion?.name ?? '—'}
                  </td>
                  <td className="px-4 py-3">
                    <span
                      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-[11px] font-bold ${
                        hymn.audio_path
                          ? 'bg-sky-50 text-sky-700'
                          : 'bg-[#f4efe6] text-[#7b705c]'
                      }`}
                    >
                      <Music2 aria-hidden="true" className="size-3" />
                      {hymn.audio_path ? 'مرفق' : 'بدون'}
                    </span>
                  </td>
                  <td className="px-4 py-3 tabular-nums">{hymn.sort_order}</td>
                  <td className="px-4 py-3">
                    <span
                      className={`rounded-full px-2.5 py-1 text-[11px] font-bold ${
                        hymn.is_published
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-amber-50 text-amber-800'
                      }`}
                    >
                      {hymn.is_published ? 'منشور' : 'مسودة'}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap items-center gap-2">
                      <Link
                        href={`/dashboard/hymns/${hymn.id}/edit`}
                        className="rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 text-xs font-bold text-ink transition hover:border-navy hover:text-navy"
                      >
                        تعديل
                      </Link>
                      <PublishToggle
                        action={toggleHymnPublishedAction}
                        id={hymn.id}
                        isPublished={hymn.is_published}
                      />
                      <DeleteButton
                        action={deleteHymnAction}
                        id={hymn.id}
                        entityLabel="اللحن"
                        confirmMessage={`هل أنت متأكد من حذف اللحن «${hymn.title}»؟ سيُحذف التسجيل الصوتي أيضاً.`}
                      />
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {total > 0 ? (
        <div className="mt-5 flex flex-wrap items-center justify-between gap-3 text-xs text-[#7b705c]">
          <p>
            عرض {firstShown}–{lastShown} من {total} لحن
          </p>
          <div className="flex items-center gap-2">
            {filters.page > 1 ? (
              <Link
                href={buildHymnsHref(filters, filters.page - 1)}
                className="inline-flex items-center gap-1 rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 font-bold text-ink"
              >
                <ChevronRight aria-hidden="true" className="size-3.5" />
                السابق
              </Link>
            ) : null}
            <span className="px-2 font-bold text-ink">
              صفحة {filters.page} من {pageCount}
            </span>
            {filters.page < pageCount ? (
              <Link
                href={buildHymnsHref(filters, filters.page + 1)}
                className="inline-flex items-center gap-1 rounded-full border border-[#e3d4c0] bg-white px-3 py-1.5 font-bold text-ink"
              >
                التالي
                <ChevronLeft aria-hidden="true" className="size-3.5" />
              </Link>
            ) : null}
          </div>
        </div>
      ) : null}
    </section>
  );
}
