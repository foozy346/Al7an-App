import { act, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

const router = vi.hoisted(() => ({
  push: vi.fn(),
  back: vi.fn(),
  refresh: vi.fn(),
}));

vi.mock('next/navigation', () => ({
  useRouter: () => router,
}));

import { HymnForm } from './hymn-form';

const STAGE_ID = '10000000-0000-4000-8000-000000000001';
const OCCASION_ID = '30000000-0000-4000-8000-000000000001';

class FakeXhr {
  static instances: FakeXhr[] = [];

  upload = {
    onprogress: null as
      | ((event: { lengthComputable: boolean; loaded: number; total: number }) => void)
      | null,
  };
  status = 0;
  responseText = '';
  onload: (() => void) | null = null;
  onerror: (() => void) | null = null;
  onabort: (() => void) | null = null;
  open = vi.fn();
  send = vi.fn();
  abort = vi.fn();

  constructor() {
    FakeXhr.instances.push(this);
  }
}

function renderForm() {
  return render(
    <HymnForm
      action={vi.fn(async () => ({ status: 'idle' as const }))}
      stages={[{ id: STAGE_ID, name_ar: 'ابتدائي' }]}
      occasions={[{ id: OCCASION_ID, name: 'عيد الميلاد' }]}
    />,
  );
}

function selectFile(file: File) {
  const input = screen.getByLabelText('اختيار ملف صوتي');
  fireEvent.change(input, { target: { files: [file] } });
  return input;
}

describe('hymn form', () => {
  beforeEach(() => {
    FakeXhr.instances.length = 0;
    vi.stubGlobal('XMLHttpRequest', FakeXhr);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('renders the three text editors with the correct direction', () => {
    renderForm();

    expect(screen.getByLabelText('عنوان اللحن')).toBeInTheDocument();
    expect(screen.getByLabelText('المرحلة')).toBeInTheDocument();
    expect(screen.getByLabelText('المناسبة (اختياري)')).toBeInTheDocument();

    const coptic = screen.getByLabelText('النص القبطي');
    const transliteration = screen.getByLabelText('النقل الحرفي (Transliteration)');
    const arabic = screen.getByLabelText('النص العربي');

    expect(coptic).toHaveAttribute('dir', 'ltr');
    expect(transliteration).toHaveAttribute('dir', 'ltr');
    expect(arabic).toHaveAttribute('dir', 'rtl');
    expect(coptic).toHaveClass('font-coptic');
  });

  it('shows the idle audio state before a file is chosen', () => {
    renderForm();

    expect(screen.getByText('التسجيل الصوتي')).toBeInTheDocument();
    expect(screen.getByText(/MP3 أو M4A/)).toBeInTheDocument();
    expect(screen.queryByRole('progressbar')).not.toBeInTheDocument();
    expect(screen.queryByText('إزالة الملف')).not.toBeInTheDocument();
  });

  it('shows progress, then the preview player after a successful upload', async () => {
    const { container } = renderForm();

    selectFile(new File(['audio-bytes'], 'sample.mp3', { type: 'audio/mpeg' }));

    expect(FakeXhr.instances).toHaveLength(1);
    const request = FakeXhr.instances[0]!;
    expect(request.open).toHaveBeenCalledWith('POST', '/api/hymns/audio');

    await act(async () => {
      request.upload.onprogress?.({ lengthComputable: true, loaded: 40, total: 100 });
    });

    expect(screen.getByRole('progressbar')).toHaveAttribute('aria-valuenow', '40');
    expect(screen.getByText('40%')).toBeInTheDocument();

    request.status = 200;
    request.responseText = JSON.stringify({
      path: 'hymns/sample.mp3',
      signedUrl: 'https://example.test/sample.mp3',
    });

    await act(async () => {
      request.onload?.();
    });

    await waitFor(() => {
      expect(screen.getByText('تم رفع: sample.mp3')).toBeInTheDocument();
    });
    expect(container.querySelector('input[name="audio_path"]')).toHaveValue(
      'hymns/sample.mp3',
    );
    expect(screen.getByText('إزالة الملف')).toBeInTheDocument();
    expect(container.querySelector('audio')).toHaveAttribute(
      'src',
      'https://example.test/sample.mp3',
    );
  });

  it('shows an error for an unsupported file type without uploading', () => {
    renderForm();

    selectFile(new File(['text'], 'notes.txt', { type: 'text/plain' }));

    expect(FakeXhr.instances).toHaveLength(0);
    expect(screen.getByRole('alert')).toHaveTextContent('صيغة الملف غير مدعومة');
  });

  it('shows a server error when the upload request fails', async () => {
    renderForm();

    selectFile(new File(['audio-bytes'], 'sample.mp3', { type: 'audio/mpeg' }));
    const request = FakeXhr.instances[0]!;
    request.status = 500;
    request.responseText = JSON.stringify({ error: 'تعذر رفع الملف الصوتي.' });

    await act(async () => {
      request.onload?.();
    });

    expect(screen.getByRole('alert')).toHaveTextContent('تعذر رفع الملف الصوتي.');
  });

  it('clears the stored audio path when the file is removed', async () => {
    const { container } = renderForm();

    selectFile(new File(['audio-bytes'], 'sample.mp3', { type: 'audio/mpeg' }));
    const request = FakeXhr.instances[0]!;
    request.status = 200;
    request.responseText = JSON.stringify({
      path: 'hymns/sample.mp3',
      signedUrl: 'https://example.test/sample.mp3',
    });

    await act(async () => {
      request.onload?.();
    });

    await act(async () => {
      screen.getByText('إزالة الملف').click();
    });

    expect(container.querySelector('input[name="audio_path"]')).toHaveValue('');
    expect(screen.queryByRole('progressbar')).not.toBeInTheDocument();
    expect(screen.queryByText('إزالة الملف')).not.toBeInTheDocument();
  });
});
