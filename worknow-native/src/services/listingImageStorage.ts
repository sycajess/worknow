import * as ImagePicker from 'expo-image-picker';
import { isMockDataMode } from '../config/dataMode';
import { PLACEHOLDER_IMAGES } from '../lib/placeholders';
import {
  contentTypeForImageExt,
  deleteStorageUrlIfPresent,
  uploadBytesToStorage,
} from './firebaseStorageUpload';

function fileExtension(name: string): string {
  const idx = name.lastIndexOf('.');
  if (idx === -1) return 'jpg';
  const ext = name.slice(idx + 1).toLowerCase();
  return ext === 'jpeg' || ext === 'png' || ext === 'webp' ? ext : 'jpg';
}

export async function pickAndUploadJobImage(params: {
  employerUid: string;
  jobId: string;
  onProgress?: (p: number) => void;
}): Promise<string> {
  const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
  if (!perm.granted) {
    throw new Error('Photo library permission is required.');
  }
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ['images'],
    quality: 0.85,
  });
  if (result.canceled || !result.assets[0]) {
    throw new Error('cancelled');
  }
  const asset = result.assets[0];
  if (isMockDataMode()) {
    return asset.uri || PLACEHOLDER_IMAGES.swipeJob;
  }
  const uri = asset.uri;
  const response = await fetch(uri);
  const buffer = await response.arrayBuffer();
  const ext = fileExtension(asset.fileName ?? uri);
  const path = `job_postings/${params.employerUid}/jobs/${params.jobId}/images/${Date.now()}.${ext}`;
  return uploadBytesToStorage({
    path,
    bytes: new Uint8Array(buffer),
    contentType: contentTypeForImageExt(ext),
    onProgress: params.onProgress,
  });
}

export async function removeJobImageUrl(url: string | null | undefined): Promise<void> {
  if (isMockDataMode()) return;
  await deleteStorageUrlIfPresent(url);
}
