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
import { stageSchema, idSchema } from '@/lib/validation/content';
import { checkboxValue, formDataToRecord } from '@/lib/validation/form-data';

function stagePayload(formData: FormData) {
  return {
    ...formDataToRecord(formData),
    is_active: checkboxValue(formData, 'is_active'),
  };
}

function refreshStages() {
  revalidatePath('/dashboard');
  revalidatePath('/dashboard/stages');
  revalidatePath('/dashboard/classes');
  revalidatePath('/dashboard/hymns');
}

export async function createStageAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsed = stageSchema.safeParse(stagePayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('stages')
    .insert(parsed.data)
    .select('id')
    .single();

  if (error || !data) {
    return mutationErrorState(error, 'تعذر إضافة المرحلة. حاول مرة أخرى.');
  }

  refreshStages();
  return successState('تمت إضافة المرحلة بنجاح.', `/dashboard/stages/${data.id}/edit`);
}

export async function updateStageAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('المرحلة غير صالحة.');

  const parsed = stageSchema.safeParse(stagePayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('stages')
    .update(parsed.data)
    .eq('id', parsedId.data)
    .select('id')
    .maybeSingle();

  if (error) {
    return mutationErrorState(error, 'تعذر تحديث المرحلة. حاول مرة أخرى.');
  }
  if (!data) return errorState('لم يتم العثور على المرحلة.');

  refreshStages();
  return successState('تم تحديث المرحلة بنجاح.');
}

export async function deleteStageAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('المرحلة غير صالحة.');

  const { data, error } = await admin.supabase
    .from('stages')
    .delete()
    .eq('id', parsedId.data)
    .select('id');

  if (error?.code === '23503') {
    return errorState(
      'لا يمكن حذف المرحلة لوجود ألحان مرتبطة بها. انقل الألحان إلى مرحلة أخرى أو احذفها أولاً.',
    );
  }
  if (error) {
    return mutationErrorState(error, 'تعذر حذف المرحلة. حاول مرة أخرى.');
  }
  if (!data || data.length === 0) return errorState('لم يتم العثور على المرحلة.');

  refreshStages();
  return successState('تم حذف المرحلة بنجاح.');
}
