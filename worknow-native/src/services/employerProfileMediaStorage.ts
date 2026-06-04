import * as DocumentPicker from 'expo-document-picker';
import * as ImagePicker from 'expo-image-picker';
import { isMockDataMode } from '../config/dataMode';
import { PLACEHOLDER_IMAGES } from '../lib/placeholders';
import type { WorkerProfileDocument } from '../domain/types';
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

export async function pickAndUploadEmployerLogo(params: {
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
  if (isMockDataMode()) return asset.uri || PLACEHOLDER_IMAGES.company;

  const ext = imageExt(asset.fileName ?? asset.uri);
  const path = `employer_profiles/${params.uid}/logo/${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: contentTypeForImageExt(ext),
    onProgress: params.onProgress,
  });
}

export async function pickAndUploadEmployerDocument(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<WorkerProfileDocument> {
  const result = await DocumentPicker.getDocumentAsync({
    type: ['application/pdf', 'application/msword', 'text/plain'],
    copyToCacheDirectory: true,
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  const name = asset.name?.trim() || 'document.pdf';
  if (isMockDataMode()) {
    return {
      url: 'mock://employer-doc',
      name,
      sizeBytes: asset.size ?? 0,
      uploadedAtMs: Date.now(),
    };
  }
  const bytes = await readUriBytes(asset.uri);
  if (bytes.length > MAX_DOC_BYTES) {
    throw new Error('File is too large. Maximum size is 10 MB.');
  }
  const ext = docExt(name);
  const path = `employer_profiles/${params.uid}/documents/${Date.now()}.${ext}`;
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

export async function removeEmployerMediaUrl(url: string | null | undefined): Promise<void> {
  if (isMockDataMode()) return;
  await deleteStorageUrlIfPresent(url);
}

export async function pickAndUploadEmployerShowcasePhoto(params: {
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
  if (isMockDataMode()) return asset.uri || PLACEHOLDER_IMAGES.company;

  const ext = imageExt(asset.fileName ?? asset.uri);
  const path = `employer_profiles/${params.uid}/photos/showcase_${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: contentTypeForImageExt(ext),
    onProgress: params.onProgress,
  });
}

export async function pickAndUploadEmployerShowcaseVideo(params: {
  uid: string;
  onProgress?: (p: number) => void;
}): Promise<string> {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) throw new Error('Photo library permission is required.');
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ['videos'],
    quality: 0.85,
  });
  if (result.canceled || !result.assets[0]) throw new Error('cancelled');
  const asset = result.assets[0];
  if (isMockDataMode()) return asset.uri || PLACEHOLDER_IMAGES.company;

  const ext = 'mp4';
  const path = `employer_profiles/${params.uid}/videos/${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: await readUriBytes(asset.uri),
    contentType: 'video/mp4',
    onProgress: params.onProgress,
  });
}
