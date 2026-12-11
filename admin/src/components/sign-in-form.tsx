'use client';

import { useRouter } from 'next/navigation';
import { useState } from 'react';

import { homePathForRole, type ProfileRole } from '@/lib/auth/profile';
import { createClient } from '@/lib/supabase/client';

const EMAIL_PATTERN = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

const messages = {
  invalidEmail: 'أدخل بريداً إلكترونياً صحيحاً.',
  passwordRequired: 'أدخل كلمة المرور.',
  invalidCredentials: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  profileLoadFailed: 'تعذر تحميل بيانات الحساب. تواصل مع مسؤول النظام.',
  generic: 'تعذر تسجيل الدخول. حاول مرة أخرى.',
};

export function SignInForm() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (isSubmitting) {
      return;
    }

    const trimmedEmail = email.trim();
    if (!EMAIL_PATTERN.test(trimmedEmail)) {
      setError(messages.invalidEmail);
      return;
    }
    if (!password) {
      setError(messages.passwordRequired);
      return;
    }

    setError(null);
    setIsSubmitting(true);

    try {
      const supabase = createClient();
      const { data, error: signInError } = await supabase.auth.signInWithPassword({
        email: trimmedEmail,
        password,
      });

      if (signInError || !data.user) {
        setError(messages.invalidCredentials);
        return;
      }

      const { data: profile, error: profileError } = await supabase
        .from('profiles')
        .select('role')
        .eq('id', data.user.id)
        .maybeSingle();

      if (profileError) {
        setError(messages.profileLoadFailed);
        return;
      }

      const role = (profile?.role ?? 'user') as ProfileRole;
      router.replace(homePathForRole(role));
      router.refresh();
    } catch {
      setError(messages.generic);
    } finally {
      setIsSubmitting(false);
    }
  }

  return (
    <form className="space-y-5" onSubmit={handleSubmit} noValidate>
      <div>
        <label className="field-label" htmlFor="email">
          البريد الإلكتروني
        </label>
        <input
          id="email"
          name="email"
          type="email"
          autoComplete="email"
          dir="ltr"
          className="field-input text-left"
          placeholder="name@example.com"
          value={email}
          onChange={(event) => {
            setEmail(event.target.value);
            if (error) setError(null);
          }}
        />
      </div>

      <div>
        <label className="field-label" htmlFor="password">
          كلمة المرور
        </label>
        <input
          id="password"
          name="password"
          type="password"
          autoComplete="current-password"
          dir="ltr"
          className="field-input text-left"
          placeholder="••••••••"
          value={password}
          onChange={(event) => {
            setPassword(event.target.value);
            if (error) setError(null);
          }}
        />
      </div>

      {error ? (
        <p
          role="alert"
          className="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium leading-6 text-red-700"
        >
          {error}
        </p>
      ) : null}

      <button
        type="submit"
        className="btn-primary"
        disabled={isSubmitting}
        aria-busy={isSubmitting}
      >
        {isSubmitting ? (
          <>
            <span
              aria-hidden="true"
              className="size-4 animate-spin rounded-full border-2 border-white/40 border-t-white"
            />
            جارٍ تسجيل الدخول...
          </>
        ) : (
          'تسجيل الدخول'
        )}
      </button>

      <p className="text-center text-xs font-medium leading-6 text-[#7b705c]">
        الدخول متاح لمسؤولي الخدمة فقط. للحصول على حساب تواصل مع مسؤول النظام.
      </p>
    </form>
  );
}
