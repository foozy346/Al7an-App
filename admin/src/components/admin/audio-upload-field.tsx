'use client';

import { useEffect, useId, useRef, useState } from 'react';
import { Music2, Trash2, UploadCloud } from 'lucide-react';

const MAX_AUDIO_BYTES = 25 * 1024 * 1024;
const ALLOWED_EXTENSIONS = ['mp3', 'm4a', 'aac', 'wav'];

type UploadStatus = 'idle' | 'uploading' | 'uploaded' | 'error';

export function AudioUploadField({
  initialPath,
  initialUrl,
  onUploadingChange,
}: {
  initialPath?: string | null;
  initialUrl?: string | null;
  onUploadingChange?: (uploading: boolean) => void;
}) {
  const inputId = useId();
  const inputRef = useRef<HTMLInputElement>(null);
  const requestRef = useRef<XMLHttpRequest | null>(null);
  const [audioPath, setAudioPath] = useState(initialPath ?? '');
  const [previewUrl, setPreviewUrl] = useState(initialUrl ?? '');
  const [status, setStatus] = useState<UploadStatus>(initialPath ? 'uploaded' : 'idle');
  const [progress, setProgress] = useState(0);
  const [fileName, setFileName] = useState('');
  const [message, setMessage] = useState<string | null>(null);

  useEffect(() => {
    onUploadingChange?.(status === 'uploading');
  }, [status, onUploadingChange]);

  useEffect(() => {
    return () => {
      requestRef.current?.abort();
    };
  }, []);

  function clearFileInput() {
    if (inputRef.current) inputRef.current.value = '';
  }

  function removeAudio() {
    requestRef.current?.abort();
    setAudioPath('');
    setPreviewUrl('');
    setStatus('idle');
    setProgress(0);
    setFileName('');
    setMessage(null);
    clearFileInput();
  }

  function upload(file: File) {
    const extension = file.name.split('.').pop()?.toLowerCase() ?? '';
    if (!ALLOWED_EXTENSIONS.includes(extension)) {
      setStatus('error');
      setMessage('صيغة الملف غير مدعومة. استخدم MP3 أو M4A أو AAC أو WAV.');
      clearFileInput();
      return;
    }

    if (file.size > MAX_AUDIO_BYTES) {
      setStatus('error');
      setMessage('حجم الملف يتجاوز 25 ميجابايت.');
      clearFileInput();
      return;
    }

    requestRef.current?.abort();
    setStatus('uploading');
    setProgress(0);
    setFileName(file.name);
    setMessage(null);

    const formData = new FormData();
    formData.append('file', file);

    const xhr = new XMLHttpRequest();
    requestRef.current = xhr;
    xhr.open('POST', '/api/hymns/audio');

    xhr.upload.onprogress = (event) => {
      if (event.lengthComputable) {
        setProgress(Math.round((event.loaded / event.total) * 100));
      }
    };

    xhr.onload = () => {
      let payload: {
        path?: string;
        signedUrl?: string | null;
        error?: string;
        warning?: string;
      } = {};

      try {
        payload = JSON.parse(xhr.responseText) as typeof payload;
      } catch {
        payload = {};
      }

      if (xhr.status >= 200 && xhr.status < 300 && payload.path) {
        setAudioPath(payload.path);
        setPreviewUrl(payload.signedUrl ?? '');
        setStatus('uploaded');
        setProgress(100);
        setMessage(payload.warning ?? null);
        return;
      }

      setStatus('error');
      setMessage(payload.error ?? 'تعذر رفع الملف الصوتي. حاول مرة أخرى.');
    };

    xhr.onerror = () => {
      setStatus('error');
      setMessage('تعذر الاتصال بالخادم أثناء رفع الملف.');
    };

    xhr.onabort = () => {
      if (requestRef.current === xhr) setStatus('idle');
    };

    xhr.send(formData);
  }

  return (
    <section className="rounded-3xl border border-[#efe4d4] bg-[#fffcf7] p-5">
      <input type="hidden" name="audio_path" value={audioPath} />

      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-2">
          <span className="flex size-9 items-center justify-center rounded-xl bg-navy/10 text-navy">
            <Music2 aria-hidden="true" className="size-4" />
          </span>
          <div>
            <h3 className="text-sm font-extrabold text-ink">التسجيل الصوتي</h3>
            <p className="text-xs text-[#8a7f6b]">
              MP3 أو M4A أو AAC أو WAV، بحد أقصى 25 ميجابايت.
            </p>
          </div>
        </div>
        {audioPath ? (
          <button
            type="button"
            onClick={removeAudio}
            className="inline-flex items-center gap-1.5 rounded-full border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-bold text-red-700 transition hover:bg-red-100"
          >
            <Trash2 aria-hidden="true" className="size-3.5" />
            إزالة الملف
          </button>
        ) : null}
      </div>

      <div className="mt-4">
        <label
          htmlFor={inputId}
          className="inline-flex cursor-pointer items-center gap-2 rounded-2xl border border-dashed border-[#d8c6ae] bg-white px-4 py-3 text-sm font-bold text-ink transition hover:border-navy hover:text-navy"
        >
          <UploadCloud aria-hidden="true" className="size-4" />
          {audioPath ? 'استبدال الملف الصوتي' : 'اختيار ملف صوتي'}
        </label>
        <input
          ref={inputRef}
          id={inputId}
          type="file"
          accept=".mp3,.m4a,.aac,.wav,audio/mpeg,audio/mp4,audio/aac,audio/wav"
          className="sr-only"
          onChange={(event) => {
            const file = event.target.files?.[0];
            if (file) upload(file);
          }}
        />
      </div>

      {status === 'uploading' ? (
        <div className="mt-4">
          <div className="flex items-center justify-between text-xs font-bold text-navy">
            <span>جارٍ رفع الملف...</span>
            <span>{progress}%</span>
          </div>
          <div
            role="progressbar"
            aria-label="تقدم رفع الملف الصوتي"
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={progress}
            className="mt-2 h-2 overflow-hidden rounded-full bg-[#e9dccb]"
          >
            <div
              className="h-full rounded-full bg-navy transition-all"
              style={{ width: `${progress}%` }}
            />
          </div>
        </div>
      ) : null}

      {status === 'uploaded' ? (
        <div className="mt-4 space-y-3">
          <p className="text-xs font-bold text-emerald-700">
            {fileName ? `تم رفع: ${fileName}` : 'يوجد ملف صوتي محفوظ لهذا اللحن.'}
          </p>
          {previewUrl ? (
            <audio controls preload="none" src={previewUrl} className="w-full">
              متصفحك لا يدعم تشغيل الصوت.
            </audio>
          ) : (
            <p className="text-xs text-[#8a7f6b]">
              الملف محفوظ، لكن رابط المعاينة غير متاح الآن. احفظ اللحن ثم أعد تحميل
              الصفحة.
            </p>
          )}
        </div>
      ) : null}

      {message ? (
        <p
          role={status === 'error' ? 'alert' : 'status'}
          className={`mt-3 rounded-2xl px-3 py-2 text-xs font-medium leading-6 ${
            status === 'error' ? 'bg-red-50 text-red-700' : 'bg-amber-50 text-amber-800'
          }`}
        >
          {message}
        </p>
      ) : null}
    </section>
  );
}
