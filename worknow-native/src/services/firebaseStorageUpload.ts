import { deleteObject, getDownloadURL, ref, uploadBytesResumable } from 'firebase/storage';
import { storage } from '../firebase/config';

export async function uploadBytesToStorage(params: {
  path: string;
  bytes: Uint8Array;
  contentType: string;
  onProgress?: (progress: number) => void;
}): Promise<string> {
  const storageRef = ref(storage, params.path);
  const task = uploadBytesResumable(storageRef, params.bytes, {
    contentType: params.contentType,
  });
  return new Promise((resolve, reject) => {
    task.on(
      'state_changed',
      (snap) => {
        if (snap.totalBytes > 0) {
          params.onProgress?.(snap.bytesTransferred / snap.totalBytes);
        }
      },
      reject,
      async () => {
        params.onProgress?.(1);
        resolve(await getDownloadURL(storageRef));
      },
    );
  });
}

/** Delete object from a Firebase Storage download URL (best-effort). */
export async function deleteStorageUrlIfPresent(url?: string | null): Promise<void> {
  const trimmed = url?.trim() ?? '';
  if (!trimmed || trimmed.startsWith('mock://')) return;
  try {
    const encoded = trimmed.split('/o/')[1]?.split('?')[0];
    if (!encoded) return;
    const path = decodeURIComponent(encoded);
    await deleteObject(ref(storage, path));
  } catch {
    // best-effort cleanup
  }
}

export function contentTypeForImageExt(ext: string): string {
  switch (ext.toLowerCase()) {
    case 'png':
      return 'image/png';
    case 'webp':
      return 'image/webp';
    default:
      return 'image/jpeg';
  }
}

export function contentTypeForDocExt(ext: string): string {
  switch (ext.toLowerCase()) {
    case 'doc':
      return 'application/msword';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'txt':
      return 'text/plain';
    default:
      return 'application/pdf';
  }
}
