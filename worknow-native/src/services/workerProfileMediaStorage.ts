import * as DocumentPicker from 'expo-document-picker';
import * as ImagePicker from 'expo-image-picker';
import { isMockDataMode } from '../config/dataMode';
import { PLACEHOLDER_IMAGES } from '../lib/placeholders';
import {
  contentTypeForDocExt,
  contentTypeForImageExt,
  deleteStorageUrlIfPresent,
  uploadBytesToStorage,
} from './firebaseStorageUpload';

const MAX_DOC_BYTES = 10 * 1024 * 1024;

function imageExt(name: string): string {
  const idx = name.lastIndexOf('.');
  if (idx === -1) return 'jpg';
  const ext = name.slice(idx + 1).toLowerCase();
  return ext === 'jpeg' || ext === 'png' || ext === 'webp' ? ext : 'jpg';
}

/** Suffix for `worker_profiles/.../videos/` — must match Storage rules (mp4 | mov only). */
function storageVideoKey(name: string): 'mp4' | 'mov' {
  const idx = name.lastIndexOf('.');
  if (idx === -1) return 'mp4';
  const ext = name.slice(idx + 1).toLowerCase();
  if (ext === 'mov') return 'mov';
  return 'mp4';
}

function docExt(name: string): string {
  const idx = name.lastIndexOf('.');
  if (idx === -1) return 'pdf';
  const ext = name.slice(idx + 1).toLowerCase();
  return ['pdf', 'doc', 'docx', 'txt'].includes(ext) ? ext : 'pdf';
}

async function readUriBytes(uri: string): Promise<Uint8Array> {
  const response = await fetch(uri);
  return new Uint8Array(await response.arrayBuffer());
}

export async function pickAndUploadShowcasePhoto(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<string> {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) throw new Error('Photo library permission is required.');
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ['images'],
    quality: 0.85,
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  if (isMockDataMode()) return asset.uri || PLACEHOLDER_IMAGES.photoLatte;

  const ext = imageExt(asset.fileName ?? asset.uri);
  const path = `worker_profiles/${params.uid}/photos/showcase_${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: contentTypeForImageExt(ext),
    onProgress: params.onProgress,
  });
}

export async function pickAndUploadProfilePhoto(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<string> {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) throw new Error('Photo library permission is required.');
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ['images'],
    quality: 0.85,
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  if (isMockDataMode()) return asset.uri || PLACEHOLDER_IMAGES.profileHero;

  const ext = imageExt(asset.fileName ?? asset.uri);
  const path = `worker_profiles/${params.uid}/photos/${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: contentTypeForImageExt(ext),
    onProgress: params.onProgress,
  });
}

export async function pickAndUploadProfileVideo(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<string> {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) throw new Error('Media library permission is required.');
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ['videos'],
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  if (isMockDataMode()) return asset.uri;

  const key = storageVideoKey(asset.fileName ?? 'video.mp4');
  const path = `worker_profiles/${params.uid}/videos/${Date.now()}.${key}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: key === 'mov' ? 'video/quicktime' : 'video/mp4',
    onProgress: params.onProgress,
  });
}

export type WorkerProfileDocumentMeta = {
  url: string;
  name: string;
  sizeBytes: number;
  uploadedAtMs: number;
};

export type PickedResumeFile = {
  bytes: Uint8Array;
  name: string;
  uri: string;
};

export async function pickResumeFile(): Promise<PickedResumeFile> {
  const result = await DocumentPicker.getDocumentAsync({
    type: [
      'application/pdf',
      'application/msword',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'text/plain',
    ],
    copyToCacheDirectory: true,
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  const name = asset.name?.trim() || 'resume.pdf';
  const bytes = await readUriBytes(asset.uri);
  return { bytes, name, uri: asset.uri };
}

export async function uploadResumeBytes(params: {
  uid: string;
  bytes: Uint8Array;
  name: string;
  onProgress?: (p: number) => void;
}): Promise<WorkerProfileDocumentMeta> {
  const { bytes, name, uid } = params;
  if (isMockDataMode()) {
    return {
      url: 'mock://resume',
      name,
      sizeBytes: bytes.length,
      uploadedAtMs: Date.now(),
    };
  }
  if (bytes.length > MAX_DOC_BYTES) {
    throw new Error('File is too large. Maximum size is 10 MB.');
  }
  const ext = docExt(name);
  const path = `worker_profiles/${uid}/documents/${Date.now()}.${ext}`;
  const url = await uploadBytesToStorage({
    path,
    bytes,
    contentType: contentTypeForDocExt(ext),
    onProgress: params.onProgress,
  });
  return {
    url,
    name,
    sizeBytes: bytes.length,
    uploadedAtMs: Date.now(),
  };
}

export async function pickAndUploadResume(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<WorkerProfileDocumentMeta> {
  const picked = await pickResumeFile();
  return uploadResumeBytes({
    uid: params.uid,
    bytes: picked.bytes,
    name: picked.name,
    onProgress: params.onProgress,
  });
}

export async function removeMediaUrl(url: string | null | undefined): Promise<void> {
  if (isMockDataMode()) return;
  await deleteStorageUrlIfPresent(url);
}
