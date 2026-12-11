export type ProfileRole = 'admin' | 'user';

export type Profile = {
  id: string;
  email: string;
  full_name: string | null;
  role: ProfileRole;
};

export function homePathForRole(role: ProfileRole | null | undefined): string {
  return role === 'admin' ? '/dashboard' : '/no-access';
}
