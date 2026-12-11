import { describe, expect, it } from 'vitest';

import { homePathForRole } from './profile';

describe('homePathForRole', () => {
  it('sends admins to the dashboard', () => {
    expect(homePathForRole('admin')).toBe('/dashboard');
  });

  it('sends regular users to the no-access screen', () => {
    expect(homePathForRole('user')).toBe('/no-access');
  });

  it('treats a missing role as a regular user', () => {
    expect(homePathForRole(null)).toBe('/no-access');
    expect(homePathForRole(undefined)).toBe('/no-access');
  });
});
