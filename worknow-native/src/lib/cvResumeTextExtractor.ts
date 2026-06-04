import JSZip from 'jszip';
import { Platform } from 'react-native';

/** Maximum file size for client-side CV text extraction (bytes). Flutter parity. */
export const CV_RESUME_MAX_EXTRACT_BYTES = 8 * 1024 * 1024;

function extension(fileName: string): string {
  const i = fileName.lastIndexOf('.');
  if (i < 0 || i >= fileName.length - 1) return '';
  return fileName.substring(i + 1).toLowerCase().trim();
}

function decodeUtf8Lenient(bytes: Uint8Array): string | null {
  try {
    return new TextDecoder('utf-8', { fatal: false }).decode(bytes);
  } catch {
    return null;
  }
}

async function extractDocxPlainText(bytes: Uint8Array): Promise<string | null> {
  try {
    const archive = await JSZip.loadAsync(bytes);
    const docFile = archive.file('word/document.xml');
    if (!docFile) return null;
    const xmlStr = await docFile.async('string');
    const buffer: string[] = [];
    const re = /<w:t[^>]*>([^<]*)<\/w:t>/g;
    let m: RegExpExecArray | null;
    while ((m = re.exec(xmlStr)) !== null) {
      buffer.push(m[1] ?? '', ' ');
    }
    const s = buffer.join('').replace(/\s+/g, ' ').trim();
    return s.length > 0 ? s : null;
  } catch {
    return null;
  }
}

async function extractPdfPlainText(bytes: Uint8Array): Promise<string | null> {
  if (Platform.OS !== 'web') {
    return null;
  }
  try {
    const pdfjs = await import('pdfjs-dist/legacy/build/pdf.mjs');
    const loadingTask = pdfjs.getDocument({ data: bytes });
    const doc = await loadingTask.promise;
    const parts: string[] = [];
    for (let i = 1; i <= doc.numPages; i++) {
      const page = await doc.getPage(i);
      const content = await page.getTextContent();
      const pageText = content.items
        .map((item) => ('str' in item ? String(item.str) : ''))
        .join(' ');
      if (pageText.trim()) parts.push(pageText);
    }
    await doc.destroy();
    const s = parts.join('\n').trim();
    return s.length > 0 ? s : null;
  } catch {
    return null;
  }
}

/** Plain-text extraction from PDF (web), DOCX, and TXT. Legacy `.doc` is not supported. */
export async function extractCvResumePlainText(params: {
  bytes: Uint8Array;
  fileName: string;
}): Promise<string | null> {
  const { bytes, fileName } = params;
  if (bytes.length === 0) return null;
  const ext = extension(fileName);
  switch (ext) {
    case 'txt':
      return decodeUtf8Lenient(bytes);
    case 'docx':
      return extractDocxPlainText(bytes);
    case 'pdf':
      return extractPdfPlainText(bytes);
    case 'doc':
      return null;
    default:
      return null;
  }
}

export function cvExtractUnsupportedMessage(fileName: string): string {
  const ext = extension(fileName);
  if (ext === 'doc') {
    return 'Legacy .doc files are not supported. Try PDF, DOCX, or TXT.';
  }
  if (ext === 'pdf' && Platform.OS !== 'web') {
    return 'PDF text extraction works on web. Try DOCX or TXT on mobile, or use the web app.';
  }
  return 'Could not read that file. Try PDF (web), DOCX, or TXT.';
}
