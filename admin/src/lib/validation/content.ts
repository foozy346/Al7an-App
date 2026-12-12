import { z } from 'zod';

const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

function nullableText(max: number, message: string) {
  return z.preprocess(
    (value) =>
      typeof value === 'string' && value.trim() === '' ? null : (value ?? null),
    z.string().trim().max(max, message).nullable(),
  );
}

function nullableUuid(message: string) {
  return z.preprocess(
    (value) =>
      typeof value === 'string' && value.trim() === '' ? null : (value ?? null),
    z.string().uuid(message).nullable(),
  );
}

function nullableInteger(min: number, max: number, message: string) {
  return z.preprocess(
    (value) =>
      typeof value === 'string' && value.trim() === '' ? null : (value ?? null),
    z.coerce.number().int(message).min(min, message).max(max, message).nullable(),
  );
}

const sortOrder = z.coerce
  .number()
  .int('ترتيب العرض يجب أن يكون رقماً صحيحاً.')
  .min(0, 'ترتيب العرض لا يمكن أن يكون سالباً.')
  .max(100000, 'ترتيب العرض كبير جداً.')
  .default(0);

export const idSchema = z.string().uuid('المعرّف غير صالح.');

export const stageSchema = z.object({
  name_ar: z
    .string()
    .trim()
    .min(2, 'اسم المرحلة مطلوب (حرفان على الأقل).')
    .max(120, 'اسم المرحلة طويل جداً.'),
  name_en: nullableText(120, 'الاسم الإنجليزي طويل جداً.'),
  description: nullableText(1000, 'الوصف طويل جداً.'),
  sort_order: sortOrder,
  is_active: z.boolean().default(true),
});

export const classSchema = z.object({
  stage_id: z.string().uuid('اختر مرحلة صحيحة.'),
  name_ar: z
    .string()
    .trim()
    .min(2, 'اسم الفصل مطلوب (حرفان على الأقل).')
    .max(120, 'اسم الفصل طويل جداً.'),
  name_en: nullableText(120, 'الاسم الإنجليزي طويل جداً.'),
  description: nullableText(1000, 'الوصف طويل جداً.'),
  teacher_name: nullableText(120, 'اسم المعلم طويل جداً.'),
  day_of_week: nullableInteger(0, 6, 'يوم الأسبوع غير صالح.'),
  starts_at: z.preprocess(
    (value) =>
      typeof value === 'string' && value.trim() === '' ? null : (value ?? null),
    z
      .string()
      .regex(/^([01]\d|2[0-3]):[0-5]\d$/, 'وقت البداية غير صالح.')
      .nullable(),
  ),
  duration_minutes: nullableInteger(
    1,
    600,
    'مدة الحصة يجب أن تكون بين دقيقة و600 دقيقة.',
  ),
  is_active: z.boolean().default(true),
});

export const occasionTypeSchema = z.enum([
  'annual',
  'fasting',
  'joyful',
  'holy_week',
  'feast',
]);

export const occasionSchema = z.object({
  name: z
    .string()
    .trim()
    .min(2, 'اسم المناسبة مطلوب (حرفان على الأقل).')
    .max(120, 'اسم المناسبة طويل جداً.'),
  type: occasionTypeSchema,
  sort_order: sortOrder,
});

export const hymnSchema = z
  .object({
    title: z
      .string()
      .trim()
      .min(2, 'عنوان اللحن مطلوب (حرفان على الأقل).')
      .max(200, 'عنوان اللحن طويل جداً.'),
    stage_id: z.string().uuid('اختر مرحلة صحيحة.'),
    occasion_id: nullableUuid('اختر مناسبة صحيحة.'),
    audio_path: nullableText(500, 'مسار الملف الصوتي طويل جداً.'),
    coptic_text: z.string().max(20000, 'النص القبطي طويل جداً.').trim().default(''),
    transliteration: z.string().max(20000, 'النقل الحرفي طويل جداً.').trim().default(''),
    arabic_text: z.string().max(20000, 'النص العربي طويل جداً.').trim().default(''),
    sort_order: sortOrder,
    is_published: z.boolean().default(false),
  })
  .superRefine((value, context) => {
    if (!value.coptic_text && !value.transliteration && !value.arabic_text) {
      context.addIssue({
        code: 'custom',
        path: ['coptic_text'],
        message: 'أدخل النص القبطي أو النقل الحرفي أو النص العربي على الأقل.',
      });
    }
  });

export const hymnPublishSchema = z.object({
  id: z.string().uuid('اللحن غير صالح.'),
  is_published: z.enum(['true', 'false']),
});

export type HymnFilters = {
  q: string;
  stage_id: string;
  occasion_id: string;
  page: number;
};

export function parseHymnFilters(
  input: Record<string, string | string[] | undefined>,
): HymnFilters {
  const first = (value: string | string[] | undefined) =>
    Array.isArray(value) ? value[0] : value;

  const rawStage = first(input.stage_id) ?? '';
  const rawOccasion = first(input.occasion_id) ?? '';
  const rawPage = Number.parseInt(first(input.page) ?? '1', 10);

  return {
    q: (first(input.q) ?? '').trim().slice(0, 120),
    stage_id: UUID_PATTERN.test(rawStage) ? rawStage : '',
    occasion_id: UUID_PATTERN.test(rawOccasion) ? rawOccasion : '',
    page: Number.isFinite(rawPage) && rawPage > 0 ? rawPage : 1,
  };
}

export function buildHymnsHref(filters: HymnFilters, page = filters.page): string {
  const params = new URLSearchParams();
  if (filters.q) params.set('q', filters.q);
  if (filters.stage_id) params.set('stage_id', filters.stage_id);
  if (filters.occasion_id) params.set('occasion_id', filters.occasion_id);
  if (page > 1) params.set('page', String(page));
  const query = params.toString();
  return query ? `/dashboard/hymns?${query}` : '/dashboard/hymns';
}
