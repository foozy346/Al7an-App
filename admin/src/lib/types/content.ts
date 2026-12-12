export type StageOption = {
  id: string;
  name_ar: string;
};

export type StageRecord = StageOption & {
  name_en: string | null;
  description: string | null;
  sort_order: number;
  is_active: boolean;
};

export type ClassRecord = {
  id: string;
  stage_id: string;
  name_ar: string;
  name_en: string | null;
  description: string | null;
  teacher_name: string | null;
  day_of_week: number | null;
  starts_at: string | null;
  duration_minutes: number | null;
  is_active: boolean;
};

export type OccasionRecord = {
  id: string;
  name: string;
  type: 'annual' | 'fasting' | 'joyful' | 'holy_week' | 'feast';
  sort_order: number;
};

export type HymnRecord = {
  id: string;
  title: string;
  stage_id: string;
  occasion_id: string | null;
  audio_path: string | null;
  coptic_text: string;
  transliteration: string;
  arabic_text: string;
  sort_order: number;
  is_published: boolean;
};
