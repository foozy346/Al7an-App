import { createServerClient } from '@supabase/ssr';
import { NextResponse, type NextRequest } from 'next/server';

import { homePathForRole, type ProfileRole } from '@/lib/auth/profile';

function redirectWithCookies(request: NextRequest, path: string, source: NextResponse) {
  const url = request.nextUrl.clone();
  url.pathname = path;
  url.search = '';
  const redirectResponse = NextResponse.redirect(url);
  source.cookies.getAll().forEach((cookie) => {
    redirectResponse.cookies.set(cookie);
  });
  return redirectResponse;
}

export async function middleware(request: NextRequest) {
  let response = NextResponse.next({ request });

  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  if (!supabaseUrl || !supabaseAnonKey) {
    return response;
  }

  const supabase = createServerClient(supabaseUrl, supabaseAnonKey, {
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach(({ name, value }) => {
          request.cookies.set(name, value);
        });
        response = NextResponse.next({ request });
        cookiesToSet.forEach(({ name, value, options }) => {
          response.cookies.set(name, value, options);
        });
      },
    },
  });

  const {
    data: { user },
  } = await supabase.auth.getUser();

  const { pathname } = request.nextUrl;
  const isLogin = pathname === '/login';
  const isProtected = pathname.startsWith('/dashboard');
  const isNoAccess = pathname.startsWith('/no-access');

  if (!user) {
    if (isProtected || isNoAccess) {
      return redirectWithCookies(request, '/login', response);
    }
    return response;
  }

  const { data: profile } = await supabase
    .from('profiles')
    .select('role')
    .eq('id', user.id)
    .maybeSingle();

  const role = (profile?.role ?? 'user') as ProfileRole;
  const homePath = homePathForRole(role);

  if (isLogin) {
    return redirectWithCookies(request, homePath, response);
  }

  if (isProtected && role !== 'admin') {
    return redirectWithCookies(request, homePath, response);
  }

  if (isNoAccess && role === 'admin') {
    return redirectWithCookies(request, homePath, response);
  }

  return response;
}

export const config = {
  matcher: [
    '/((?!_next/static|_next/image|favicon.ico|fonts/|.*\\.(?:svg|png|jpg|jpeg|gif|webp|ico)$).*)',
  ],
};
