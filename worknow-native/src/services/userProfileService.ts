import { doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';
import { db } from '../firebase/config';
import type { UserRole } from '../lib/session';

export type FirestoreUserProfile = {
  uid: string;
  email: string;
  role: UserRole;
};

export type FirestoreUserRole = UserRole | 'admin';

export async function getUserProfile(uid: string): Promise<FirestoreUserProfile | null> {
  const snap = await getDoc(doc(db, 'users', uid));
  if (!snap.exists()) return null;
  const data = snap.data();
  const role = data.role;
  if (role !== 'worker' && role !== 'employer') return null;
  const email = typeof data.email === 'string' ? data.email : '';
  return { uid, email, role };
}

export async function getUserFirestoreRole(uid: string): Promise<FirestoreUserRole | null> {
  const snap = await getDoc(doc(db, 'users', uid));
  if (!snap.exists()) return null;
  const role = snap.data().role;
  if (role === 'worker' || role === 'employer' || role === 'admin') return role;
  return null;
}

export async function upsertUserProfile(params: {
  uid: string;
  email: string;
  role: UserRole;
}): Promise<void> {
  const ref = doc(db, 'users', params.uid);
  const existing = await getDoc(ref);
  await setDoc(
    ref,
    {
      uid: params.uid,
      email: params.email,
      role: params.role,
      updatedAt: serverTimestamp(),
      ...(existing.exists() ? {} : { createdAt: serverTimestamp() }),
    },
    { merge: true },
  );
}
