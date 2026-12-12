import type { ZodError } from 'zod';

export type ActionState = {
  status: 'idle' | 'success' | 'error';
  message?: string;
  fieldErrors?: Record<string, string[]>;
  redirectTo?: string;
};

export const initialActionState: ActionState = { status: 'idle' };

export function successState(message: string, redirectTo?: string): ActionState {
  return { status: 'success', message, redirectTo };
}

export function errorState(message: string): ActionState {
  return { status: 'error', message };
}

export function validationState(error: ZodError): ActionState {
  const fieldErrors: Record<string, string[]> = {};
  for (const issue of error.issues) {
    const key = issue.path.length > 0 ? issue.path.join('.') : 'form';
    fieldErrors[key] = [...(fieldErrors[key] ?? []), issue.message];
  }

  return {
    status: 'error',
    message: error.issues[0]?.message ?? 'راجع البيانات المدخلة.',
    fieldErrors,
  };
}

export function mutationErrorState(
  error: { code?: string | null; message?: string } | null,
  fallback: string,
): ActionState {
  if (error?.code === '23503') {
    return errorState('لا يمكن إتمام العملية لوجود بيانات مرتبطة. أزل الارتباطات أولاً.');
  }
  if (error?.code === '23505') {
    return errorState('هذه القيمة مستخدمة بالفعل.');
  }
  if (error?.code === '42501') {
    return errorState('ليست لديك صلاحية لإجراء هذه العملية.');
  }
  return errorState(fallback);
}
