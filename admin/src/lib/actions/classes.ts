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
import { classSchema, idSchema } from '@/lib/validation/content';
import { checkboxValue, formDataToRecord } from '@/lib/validation/form-data';

function classPayload(formData: FormData) {
  return {
    ...formDataToRecord(formData),
    is_active: checkboxValue(formData, 'is_active'),
  };
}

function refreshClasses() {
  revalidatePath('/dashboard');
  revalidatePath('/dashboard/classes');
  revalidatePath('/dashboard/stages');
}

export async function createClassAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsed = classSchema.safeParse(classPayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('classes')
    .insert(parsed.data)
    .select('id')
    .single();

  if (error || !data) {
    return mutationErrorState(error, 'تعذر إضافة الفصل. حاول مرة أخرى.');
  }

  refreshClasses();
  return successState('تمت إضافة الفصل بنجاح.', `/dashboard/classes/${data.id}/edit`);
}

export async function updateClassAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('الفصل غير صالح.');

  const parsed = classSchema.safeParse(classPayload(formData));
  if (!parsed.success) return validationState(parsed.error);

  const { data, error } = await admin.supabase
    .from('classes')
    .update(parsed.data)
    .eq('id', parsedId.data)
    .select('id')
    .maybeSingle();

  if (error) {
    return mutationErrorState(error, 'تعذر تحديث الفصل. حاول مرة أخرى.');
  }
  if (!data) return errorState('لم يتم العثور على الفصل.');

  refreshClasses();
  return successState('تم تحديث الفصل بنجاح.');
}

export async function deleteClassAction(
  _previous: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const admin = await getAdminContext();
  if (!admin.ok) return errorState(admin.error);

  const parsedId = idSchema.safeParse(formData.get('id'));
  if (!parsedId.success) return errorState('الفصل غير صالح.');

  const { data, error } = await admin.supabase
    .from('classes')
    .delete()
    .eq('id', parsedId.data)
    .select('id');

  if (error) {
    return mutationErrorState(error, 'تعذر حذف الفصل. حاول مرة أخرى.');
  }
  if (!data || data.length === 0) return errorState('لم يتم العثور على الفصل.');

  refreshClasses();
  return successState('تم حذف الفصل بنجاح.');
}
