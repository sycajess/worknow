import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: 'AIzaSyAet1RqRDDORaeFtfIvaegusSbCqRjVkLA',
  authDomain: 'worknow-3af75.firebaseapp.com',
  projectId: 'worknow-3af75',
  storageBucket: 'worknow-3af75.firebasestorage.app',
  messagingSenderId: '354259919198',
  appId: '1:354259919198:web:0b55ec8f91d1e1d9ecefcf',
  measurementId: 'G-K8D39SKTDE',
};

export const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const db = getFirestore(app);
