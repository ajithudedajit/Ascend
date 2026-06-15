import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions/v1';

/**
 * Assigns the default least-privilege role and seeds the user document.
 * This is the ONLY place a default role is born; the client has no path
 * to set its own role.
 */
export const onUserCreate = functions.auth.user().onCreate(async (user) => {
  await admin.auth().setCustomUserClaims(user.uid, {
    role: 'student',
    onboarding: false,
  });

  await admin.firestore().doc(`users/${user.uid}`).set(
    {
      uid: user.uid,
      email: user.email,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      onboardingComplete: false,
    },
    { merge: true },
  );
});
