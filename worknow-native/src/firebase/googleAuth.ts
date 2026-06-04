import { GoogleSignin, isSuccessResponse } from '@react-native-google-signin/google-signin';
import { GoogleAuthProvider, getAdditionalUserInfo, signInWithCredential } from 'firebase/auth';
import { Platform } from 'react-native';
import { isExpoGo, nativeFeatureHint } from '../config/runtimeCapabilities';
import { auth } from './config';
import { GOOGLE_IOS_CLIENT_ID, GOOGLE_WEB_CLIENT_ID } from './constants';

let configured = false;

export function configureGoogleSignIn() {
  if (configured) return;
  GoogleSignin.configure({
    /** Firebase Auth ID token (Flutter `serverClientId`). */
    webClientId: GOOGLE_WEB_CLIENT_ID,
    /** Native iOS client (Flutter `firebase_options.iosClientId`). */
    iosClientId: Platform.OS === 'ios' ? GOOGLE_IOS_CLIENT_ID : undefined,
    offlineAccess: false,
  });
  configured = true;
}

export type GoogleSignInResult = {
  isNewUser: boolean;
  displayName: string | null;
};

export async function signInWithGoogleFirebase(): Promise<GoogleSignInResult> {
  if (isExpoGo()) {
    throw new Error(nativeFeatureHint('google_sign_in'));
  }
  configureGoogleSignIn();
  if (Platform.OS === 'android') {
    await GoogleSignin.hasPlayServices({ showPlayServicesUpdateDialog: true });
  }
  const response = await GoogleSignin.signIn();
  if (!isSuccessResponse(response)) {
    throw new Error('Google sign-in was cancelled.');
  }
  const idToken = response.data.idToken;
  if (!idToken) {
    throw new Error('Google sign-in did not return an ID token.');
  }
  const credential = GoogleAuthProvider.credential(idToken);
  const result = await signInWithCredential(auth, credential);
  const user = result.user;
  if (!user) {
    throw new Error('Google sign-in failed: Firebase returned no user.');
  }
  const additional = getAdditionalUserInfo(result);
  return {
    isNewUser: additional?.isNewUser ?? false,
    displayName: user.displayName ?? response.data.user.name ?? null,
  };
}

export async function signOutGoogle() {
  try {
    configureGoogleSignIn();
    await GoogleSignin.signOut();
  } catch {
    /* not signed in with Google */
  }
}
