import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';

const mocks = vi.hoisted(() => ({
  replace: vi.fn(),
  refresh: vi.fn(),
  signInWithPassword: vi.fn(),
  maybeSingle: vi.fn(),
  eq: vi.fn(),
  select: vi.fn(),
  from: vi.fn(),
}));

vi.mock('next/navigation', () => ({
  useRouter: () => ({ replace: mocks.replace, refresh: mocks.refresh }),
}));

vi.mock('@/lib/supabase/client', () => ({
  createClient: () => ({
    auth: { signInWithPassword: mocks.signInWithPassword },
    from: mocks.from,
  }),
}));

import { SignInForm } from './sign-in-form';

function wireProfile(role: 'admin' | 'user' | null, error: Error | null = null) {
  mocks.eq.mockReturnValue({ maybeSingle: mocks.maybeSingle });
  mocks.select.mockReturnValue({ eq: mocks.eq });
  mocks.from.mockReturnValue({ select: mocks.select });
  mocks.maybeSingle.mockResolvedValue({
    data: role ? { role } : null,
    error,
  });
}

async function fillAndSubmit(email: string, password: string) {
  const user = userEvent.setup();
  await user.type(screen.getByLabelText('البريد الإلكتروني'), email);
  await user.type(screen.getByLabelText('كلمة المرور'), password);
  await user.click(screen.getByRole('button', { name: 'تسجيل الدخول' }));
}

describe('admin sign-in form', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.signInWithPassword.mockResolvedValue({
      data: { user: { id: 'admin-id' } },
      error: null,
    });
    wireProfile('admin');
  });

  it('signs an admin in and routes to the dashboard', async () => {
    render(<SignInForm />);

    await fillAndSubmit('admin@al7an.test', 'Password123!');

    await waitFor(() => {
      expect(mocks.replace).toHaveBeenCalledWith('/dashboard');
    });
    expect(mocks.signInWithPassword).toHaveBeenCalledWith({
      email: 'admin@al7an.test',
      password: 'Password123!',
    });
    expect(mocks.from).toHaveBeenCalledWith('profiles');
    expect(mocks.select).toHaveBeenCalledWith('role');
    expect(mocks.eq).toHaveBeenCalledWith('id', 'admin-id');
  });

  it('routes a non-admin account to the no-access screen', async () => {
    wireProfile('user');
    render(<SignInForm />);

    await fillAndSubmit('user@al7an.test', 'Password123!');

    await waitFor(() => {
      expect(mocks.replace).toHaveBeenCalledWith('/no-access');
    });
    expect(mocks.replace).not.toHaveBeenCalledWith('/dashboard');
  });

  it('shows an Arabic validation error for an invalid email', async () => {
    render(<SignInForm />);

    await fillAndSubmit('not-an-email', 'Password123!');

    expect(await screen.findByText('أدخل بريداً إلكترونياً صحيحاً.')).toBeInTheDocument();
    expect(mocks.signInWithPassword).not.toHaveBeenCalled();
    expect(mocks.replace).not.toHaveBeenCalled();
  });

  it('shows an Arabic error when credentials are rejected', async () => {
    mocks.signInWithPassword.mockResolvedValue({
      data: { user: null },
      error: new Error('invalid credentials'),
    });
    render(<SignInForm />);

    await fillAndSubmit('admin@al7an.test', 'wrong-password');

    expect(
      await screen.findByText('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
    ).toBeInTheDocument();
    expect(mocks.replace).not.toHaveBeenCalled();
  });

  it('shows an Arabic error when the profile cannot be loaded', async () => {
    wireProfile(null, new Error('profile query failed'));
    render(<SignInForm />);

    await fillAndSubmit('admin@al7an.test', 'Password123!');

    expect(
      await screen.findByText('تعذر تحميل بيانات الحساب. تواصل مع مسؤول النظام.'),
    ).toBeInTheDocument();
    expect(mocks.replace).not.toHaveBeenCalled();
  });
});
