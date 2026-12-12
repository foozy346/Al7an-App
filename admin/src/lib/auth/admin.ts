import { redirect } from 'next/navigation';

import type { Profile } from '@/lib/auth/profile';
import { createClient } from '@/lib/supabase/server';

export type AdminFailure = {
  ok: false;
  reason: 'unauthenticated' | 'forbidden' | 'error';
  error: string;
};

export type AdminSuccess = {
  ok: true;
  supabase: Awaited<ReturnType<typeof createClient>>;
  user: { id: string; email?: string | null };
  profile: Profile;
};

export type AdminCheck = AdminSuccess | AdminFailure;

/**
 * Server-side authorization for every mutation. The middleware and layout
 * guards improve UX, but they are not trusted for writes.
 */
export async function getAdminContext(): Promise<AdminCheck> {
  const supabase = await createClient();
  const {
    data: { user },
    error: userError,
  } = await supabase.auth.getUser();

  if (userError || !user) {
    return {
      ok: false,
      reason: 'unauthenticated',
      error: 'يجب تسجيل الدخول أولاً.',
    };
  }

  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('id, email, full_name, role')
    .eq('id', user.id)
    .maybeSingle();

  if (profileError) {
    return {
      ok: false,
      reason: 'error',
      error: 'تعذر التحقق من صلاحية الحساب. حاول مرة أخرى.',
    };
  }

  if (!profile || profile.role !== 'admin') {
    return {
      ok: false,
      reason: 'forbidden',
      error: 'هذا الحساب لا يملك صلاحية إدارة المحتوى.',
    };
  }

  return {
    ok: true,
    supabase,
    user: { id: user.id, email: user.email },
    profile: profile as Profile,
  };
}

export async function requireAdminPage(): Promise<AdminSuccess> {
  const result = await getAdminContext();

  if (!result.ok) {
    redirect(result.reason === 'unauthenticated' ? '/login' : '/no-access');
  }

  return result;
}
