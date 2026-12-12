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
import { idSchema, occasionSchema } from '@/lib/validation/content';
import { formDataToRecord } from '@/lib/validation/form-data';

function refreshOccasions() {
  revalidatePath('/dashboard');
  revalidatePath('/dashboard/occasions');
  revalidatePath('/dashboard/hymns');
}

export async function createOccasionAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsed = occasionSchema.safeParse(formDataToRecord(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('occasions')
    .insert(parsed.data)
    .select('id')
    .single();

  if (error || !data) {
    return mutationErrorState(error, 'تعذر إضافة المناسبة. حاول مرة أخرى.');
  }

  refreshOccasions();
  return successState(
    'تمت إضافة المناسبة بنجاح.',
    `/dashboard/occasions/${data.id}/edit`,
  );
}

export async function updateOccasionAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('المناسبة غير صالحة.');

  const parsed = occasionSchema.safeParse(formDataToRecord(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('occasions')
    .update(parsed.data)
    .eq('id', parsedId.data)
    .select('id')
    .maybeSingle();

  if (error) {
    return mutationErrorState(error, 'تعذر تحديث المناسبة. حاول مرة أخرى.');
  }
  if (!data) return errorState('لم يتم العثور على المناسبة.');

  refreshOccasions();
  return successState('تم تحديث المناسبة بنجاح.');
}

export async function deleteOccasionAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('المناسبة غير صالحة.');

  const { data, error } = await admin.supabase
    .from('occasions')
    .delete()
    .eq('id', parsedId.data)
    .select('id');

  if (error) {
    return mutationErrorState(error, 'تعذر حذف المناسبة. حاول مرة أخرى.');
  }
  if (!data || data.length === 0) return errorState('لم يتم العثور على المناسبة.');

  refreshOccasions();
  return successState('تم حذف المناسبة بنجاح.');
}
