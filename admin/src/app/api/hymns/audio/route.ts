import { NextResponse } from 'next/server';

import { getAdminContext } from '@/lib/auth/admin';

export const runtime = 'nodejs';

const MAX_AUDIO_BYTES = 25 * 1024 * 1024;
const MIME_BY_EXTENSION: Record<string, string> = {
  mp3: 'audio/mpeg',
  m4a: 'audio/mp4',
  aac: 'audio/aac',
  wav: 'audio/wav',
};

function failure(message: string, status: number) {
  return NextResponse.json({ error: message }, { status });
}

export async function POST(request: Request) {
  const admin = await getAdminContext();
  if (!admin.ok) {
    const status =
      admin.reason === 'unauthenticated' ? 401 : admin.reason === 'forbidden' ? 403 : 500;
    return failure(admin.error, status);
  }

  let formData: FormData;
  try {
    formData = await request.formData();
  } catch {
    return failure('تعذر قراءة الملف المرفوع.', 400);
  }

  const file = formData.get('file');
  if (!(file instanceof File)) {
    return failure('اختر ملفاً صوتياً أولاً.', 400);
  }

  const extension = file.name.split('.').pop()?.toLowerCase() ?? '';
  const contentType = MIME_BY_EXTENSION[extension];
  if (!contentType) {
    return failure('صيغة الملف غير مدعومة. استخدم MP3 أو M4A أو AAC أو WAV.', 400);
  }

  if (file.size <= 0) {
    return failure('الملف الصوتي فارغ.', 400);
  }

  if (file.size > MAX_AUDIO_BYTES) {
    return failure('حجم الملف يتجاوز 25 ميجابايت.', 413);
  }

  if (file.type && !Object.values(MIME_BY_EXTENSION).includes(file.type)) {
    return failure('نوع الملف لا يطابق صيغة صوتية مدعومة.', 400);
  }

  const path = `hymns/${crypto.randomUUID()}.${extension}`;
  const bytes = await file.arrayBuffer();

  const { error: uploadError } = await admin.supabase.storage
    .from('hymn-audio')
    .upload(path, bytes, {
      contentType,
      cacheControl: '3600',
      upsert: false,
    });

  if (uploadError) {
    return failure(`تعذر رفع الملف الصوتي: ${uploadError.message}`, 500);
  }

  const { data: signed, error: signError } = await admin.supabase.storage
    .from('hymn-audio')
    .createSignedUrl(path, 60 * 60);

  if (signError) {
    return NextResponse.json({
      path,
      signedUrl: null,
      warning: 'تم رفع الملف، لكن تعذر إنشاء رابط المعاينة. احفظ اللحن ثم أعد التحميل.',
    });
  }

  return NextResponse.json({ path, signedUrl: signed.signedUrl });
}
