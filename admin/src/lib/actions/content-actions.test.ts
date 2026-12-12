import { beforeEach, describe, expect, it, vi } from 'vitest';

const mocks = vi.hoisted(() => {
  const state = {
    user: null as { id: string; email?: string } | null,
    profile: null as {
      id: string;
      email: string;
      full_name: string | null;
      role: 'admin' | 'user';
    } | null,
    single: { data: null as { id: string } | null, error: null as unknown },
    maybeSingle: { data: null as Record<string, unknown> | null, error: null as unknown },
    insertCalls: [] as Array<{ table: string; payload: Record<string, unknown> }>,
    updateCalls: [] as Array<{ table: string; payload: Record<string, unknown> }>,
  };

  return { state, revalidatePath: vi.fn() };
});

vi.mock('next/cache', () => ({
  revalidatePath: mocks.revalidatePath,
}));

vi.mock('@/lib/supabase/server', () => ({
  createClient: vi.fn(async () => {
    function makeTable(table: string) {
      const api = {
        select: vi.fn(() => api),
        eq: vi.fn(() => api),
        maybeSingle: vi.fn(async () =>
          table === 'profiles'
            ? { data: mocks.state.profile, error: null }
            : mocks.state.maybeSingle,
        ),
        single: vi.fn(async () => mocks.state.single),
        insert: vi.fn((payload: Record<string, unknown>) => {
          mocks.state.insertCalls.push({ table, payload });
          return api;
        }),
        update: vi.fn((payload: Record<string, unknown>) => {
          mocks.state.updateCalls.push({ table, payload });
          return api;
        }),
        delete: vi.fn(() => api),
      };
      return api;
    }

    return {
      auth: {
        getUser: vi.fn(async () => ({ data: { user: mocks.state.user }, error: null })),
      },
      from: vi.fn((table: string) => makeTable(table)),
      storage: {
        from: vi.fn(() => ({
          remove: vi.fn(async () => ({ error: null })),
          createSignedUrl: vi.fn(async () => ({
            data: { signedUrl: null },
            error: null,
          })),
        })),
      },
    };
  }),
}));

import { createHymnAction, toggleHymnPublishedAction } from '@/lib/actions/hymns';
import { createOccasionAction } from '@/lib/actions/occasions';
import { initialActionState } from '@/lib/actions/state';

const STAGE_ID = '10000000-0000-4000-8000-000000000001';
const HYMN_ID = '40000000-0000-4000-8000-000000000001';

function formData(values: Record<string, string>) {
  const data = new FormData();
  for (const [key, value] of Object.entries(values)) {
    data.set(key, value);
  }
  return data;
}

function signInAsAdmin() {
  mocks.state.user = { id: 'admin-id', email: 'admin@al7an.test' };
  mocks.state.profile = {
    id: 'admin-id',
    email: 'admin@al7an.test',
    full_name: 'Admin',
    role: 'admin',
  };
}

function signInAsUser() {
  mocks.state.user = { id: 'user-id', email: 'user@al7an.test' };
  mocks.state.profile = {
    id: 'user-id',
    email: 'user@al7an.test',
    full_name: 'User',
    role: 'user',
  };
}

describe('content server actions', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.state.single = { data: { id: 'created-id' }, error: null };
    mocks.state.maybeSingle = { data: { id: HYMN_ID }, error: null };
    mocks.state.insertCalls.length = 0;
    mocks.state.updateCalls.length = 0;
  });

  it('allows an admin to create an occasion', async () => {
    signInAsAdmin();

    const result = await createOccasionAction(
      initialActionState,
      formData({ name: 'عيد النيروز', type: 'feast', sort_order: '4' }),
    );

    expect(result.status).toBe('success');
    expect(result.redirectTo).toBe('/dashboard/occasions/created-id/edit');
    expect(mocks.state.insertCalls).toHaveLength(1);
    expect(mocks.state.insertCalls[0]).toMatchObject({
      table: 'occasions',
      payload: { name: 'عيد النيروز', type: 'feast', sort_order: 4 },
    });
    expect(mocks.revalidatePath).toHaveBeenCalledWith('/dashboard/occasions');
  });

  it('rejects a signed-in non-admin before writing', async () => {
    signInAsUser();

    const result = await createOccasionAction(
      initialActionState,
      formData({ name: 'عيد', type: 'feast', sort_order: '0' }),
    );

    expect(result.status).toBe('error');
    expect(result.message).toContain('لا يملك صلاحية');
    expect(mocks.state.insertCalls).toHaveLength(0);
  });

  it('rejects a signed-out visitor before writing', async () => {
    mocks.state.user = null;
    mocks.state.profile = null;

    const result = await createOccasionAction(
      initialActionState,
      formData({ name: 'عيد', type: 'feast', sort_order: '0' }),
    );

    expect(result.status).toBe('error');
    expect(result.message).toContain('يجب تسجيل الدخول');
    expect(mocks.state.insertCalls).toHaveLength(0);
  });

  it('returns validation errors instead of inserting an invalid occasion', async () => {
    signInAsAdmin();

    const result = await createOccasionAction(
      initialActionState,
      formData({ name: '', type: 'feast', sort_order: '0' }),
    );

    expect(result.status).toBe('error');
    expect(result.fieldErrors?.name?.[0]).toContain('اسم المناسبة');
    expect(mocks.state.insertCalls).toHaveLength(0);
  });

  it('allows an admin to create a hymn with all three texts and audio', async () => {
    signInAsAdmin();

    const result = await createHymnAction(
      initialActionState,
      formData({
        title: 'لحن القداس',
        stage_id: STAGE_ID,
        occasion_id: '',
        audio_path: 'hymns/example.mp3',
        coptic_text: 'Ⲡⲉⲛⲟⲩⲧ',
        transliteration: 'Penouth',
        arabic_text: 'اللهم',
        sort_order: '5',
        is_published: 'on',
      }),
    );

    expect(result.status).toBe('success');
    expect(mocks.state.insertCalls).toHaveLength(1);
    expect(mocks.state.insertCalls[0]?.table).toBe('hymns');
    expect(mocks.state.insertCalls[0]?.payload).toMatchObject({
      title: 'لحن القداس',
      stage_id: STAGE_ID,
      occasion_id: null,
      audio_path: 'hymns/example.mp3',
      is_published: true,
      sort_order: 5,
    });
  });

  it('rejects a non-admin hymn publish toggle', async () => {
    signInAsUser();

    const result = await toggleHymnPublishedAction(
      initialActionState,
      formData({ id: HYMN_ID, is_published: 'true' }),
    );

    expect(result.status).toBe('error');
    expect(result.message).toContain('لا يملك صلاحية');
    expect(mocks.state.updateCalls).toHaveLength(0);
  });

  it('allows an admin to publish a hymn', async () => {
    signInAsAdmin();

    const result = await toggleHymnPublishedAction(
      initialActionState,
      formData({ id: HYMN_ID, is_published: 'true' }),
    );

    expect(result.status).toBe('success');
    expect(result.message).toBe('تم نشر اللحن.');
    expect(mocks.state.updateCalls[0]).toMatchObject({
      table: 'hymns',
      payload: { is_published: true },
    });
  });
});
