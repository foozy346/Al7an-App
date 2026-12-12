import { describe, expect, it } from 'vitest';

import {
  buildHymnsHref,
  classSchema,
  hymnSchema,
  occasionSchema,
  parseHymnFilters,
  stageSchema,
} from './content';

const STAGE_ID = '10000000-0000-4000-8000-000000000001';
const OCCASION_ID = '30000000-0000-4000-8000-000000000001';

describe('content validation schemas', () => {
  it('accepts a valid occasion and coerces its sort order', () => {
    const result = occasionSchema.safeParse({
      name: 'عيد الميلاد',
      type: 'feast',
      sort_order: '3',
    });

    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.sort_order).toBe(3);
    }
  });

  it('rejects an unknown occasion type', () => {
    const result = occasionSchema.safeParse({
      name: 'مناسبة',
      type: 'unknown',
      sort_order: '0',
    });

    expect(result.success).toBe(false);
  });

  it('normalizes empty optional stage fields to null', () => {
    const result = stageSchema.safeParse({
      name_ar: 'ابتدائي',
      name_en: '',
      description: '',
      sort_order: '1',
      is_active: true,
    });

    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.name_en).toBeNull();
      expect(result.data.description).toBeNull();
    }
  });

  it('normalizes empty class schedule fields to null', () => {
    const result = classSchema.safeParse({
      stage_id: STAGE_ID,
      name_ar: 'فصل أول',
      name_en: '',
      description: '',
      teacher_name: '',
      day_of_week: '',
      starts_at: '',
      duration_minutes: '',
      is_active: true,
    });

    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.day_of_week).toBeNull();
      expect(result.data.starts_at).toBeNull();
      expect(result.data.duration_minutes).toBeNull();
    }
  });

  it('requires at least one hymn text column', () => {
    const result = hymnSchema.safeParse({
      title: 'لحن',
      stage_id: STAGE_ID,
      occasion_id: '',
      audio_path: '',
      coptic_text: '',
      transliteration: '',
      arabic_text: '',
      sort_order: '0',
      is_published: false,
    });

    expect(result.success).toBe(false);
    if (!result.success) {
      expect(result.error.issues[0]?.message).toContain('أدخل النص القبطي');
    }
  });

  it('accepts a hymn with only the Arabic text', () => {
    const result = hymnSchema.safeParse({
      title: 'لحن عربي',
      stage_id: STAGE_ID,
      occasion_id: OCCASION_ID,
      audio_path: 'hymns/example.mp3',
      coptic_text: '',
      transliteration: '',
      arabic_text: 'المجد لله',
      sort_order: '2',
      is_published: true,
    });

    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.arabic_text).toBe('المجد لله');
      expect(result.data.occasion_id).toBe(OCCASION_ID);
      expect(result.data.audio_path).toBe('hymns/example.mp3');
    }
  });

  it('rejects a hymn without a title', () => {
    const result = hymnSchema.safeParse({
      title: '',
      stage_id: STAGE_ID,
      arabic_text: 'نص',
    });

    expect(result.success).toBe(false);
  });
});

describe('hymn list filters', () => {
  it('keeps valid filters and ignores invalid ids', () => {
    expect(
      parseHymnFilters({
        q: '  سلام  ',
        stage_id: STAGE_ID,
        occasion_id: 'not-a-uuid',
        page: '2',
      }),
    ).toEqual({
      q: 'سلام',
      stage_id: STAGE_ID,
      occasion_id: '',
      page: 2,
    });
  });

  it('falls back to page one for invalid pagination', () => {
    expect(parseHymnFilters({ page: '0' }).page).toBe(1);
    expect(parseHymnFilters({ page: 'abc' }).page).toBe(1);
  });

  it('builds a pagination link while preserving filters', () => {
    expect(
      buildHymnsHref({ q: 'سلام', stage_id: STAGE_ID, occasion_id: '', page: 1 }, 2),
    ).toBe(`/dashboard/hymns?q=%D8%B3%D9%84%D8%A7%D9%85&stage_id=${STAGE_ID}&page=2`);
  });

  it('returns the clean list path when nothing is filtered', () => {
    expect(buildHymnsHref({ q: '', stage_id: '', occasion_id: '', page: 1 })).toBe(
      '/dashboard/hymns',
    );
  });
});
