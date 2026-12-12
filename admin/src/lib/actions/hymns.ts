'use server';

import { revalidatePath } from 'next/cache';

import { getAdminContext } from '@/lib/auth/admin';
import {
  errorState,
  mutationErrorState,
  successState,
  validationState,
  type ActionState,
} from '@/lib/actions/state';
import { hymnPublishSchema, hymnSchema, idSchema } from '@/lib/validation/content';
import { checkboxValue, formDataToRecord } from '@/lib/validation/form-data';

function hymnPayload(formData: FormData) {
  return {
    ...formDataToRecord(formData),
    is_published: checkboxValue(formData, 'is_published'),
  };
}

function refreshHymns() {
  revalidatePath('/dashboard');
  revalidatePath('/dashboard/hymns');
  revalidatePath('/dashboard/stages');
}

async function removeAudioIfUnused(
  admin: Awaited<ReturnType<typeof getAdminContext>>,
  oldPath: string | null,
  newPath: string | null,
) {
  if (!admin.ok || !oldPath || oldPath === newPath) return;
  await admin.supabase.storage.from('hymn-audio').remove([oldPath]);
}

export async function createHymnAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsed = hymnSchema.safeParse(hymnPayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('hymns')
    .insert(parsed.data)
    .select('id')
    .single();

  if (error || !data) {
    return mutationErrorState(error, 'تعذر إضافة اللحن. حاول مرة أخرى.');
  }

  refreshHymns();
  return successState('تمت إضافة اللحن بنجاح.', `/dashboard/hymns/${data.id}/edit`);
}

export async function updateHymnAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('اللحن غير صالح.');

  const parsed = hymnSchema.safeParse(hymnPayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data: existing, error: loadError } = await admin.supabase
    .from('hymns')
    .select('audio_path')
    .eq('id', parsedId.data)
    .maybeSingle();

  if (loadError) return errorState('تعذر تحميل اللحن. حاول مرة أخرى.');
  if (!existing) return errorState('لم يتم العثور على اللحن.');

  const { data, error } = await admin.supabase
    .from('hymns')
    .update(parsed.data)
    .eq('id', parsedId.data)
    .select('id')
    .maybeSingle();

  if (error) {
    return mutationErrorState(error, 'تعذر تحديث اللحن. حاول مرة أخرى.');
  }
  if (!data) return errorState('لم يتم العثور على اللحن.');

  await removeAudioIfUnused(admin, existing.audio_path, parsed.data.audio_path);

  refreshHymns();
  return successState('تم تحديث اللحن بنجاح.');
}

export async function toggleHymnPublishedAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsed = hymnPublishSchema.safeParse(formDataToRecord(formData));
  if (!parsed.success) return validationState(parsed.error);

  const isPublished = parsed.data.is_published === 'true';

  const { data, error } = await admin.supabase
    .from('hymns')
    .update({ is_published: isPublished })
    .eq('id', parsed.data.id)
    .select('id')
    .maybeSingle();

  if (error) {
    return mutationErrorState(error, 'تعذر تغيير حالة نشر اللحن. حاول مرة أخرى.');
  }
  if (!data) return errorState('لم يتم العثور على اللحن.');

  refreshHymns();
  return successState(isPublished ? 'تم نشر اللحن.' : 'تم إخفاء اللحن.');
}

export async function deleteHymnAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('اللحن غير صالح.');

  const { data: existing, error: loadError } = await admin.supabase
    .from('hymns')
    .select('audio_path')
    .eq('id', parsedId.data)
    .maybeSingle();

  if (loadError) return errorState('تعذر تحميل اللحن. حاول مرة أخرى.');
  if (!existing) return errorState('لم يتم العثور على اللحن.');

  const { data, error } = await admin.supabase
    .from('hymns')
    .delete()
    .eq('id', parsedId.data)
    .select('id');

  if (error) {
    return mutationErrorState(error, 'تعذر حذف اللحن. حاول مرة أخرى.');
  }
  if (!data || data.length === 0) return errorState('لم يتم العثور على اللحن.');

  if (existing.audio_path) {
    await admin.supabase.storage.from('hymn-audio').remove([existing.audio_path]);
  }

  refreshHymns();
  return successState('تم حذف اللحن بنجاح.');
}
