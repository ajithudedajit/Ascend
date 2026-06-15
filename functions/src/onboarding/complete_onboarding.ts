import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';

const onboardingSchema = z.object({
  displayName: z.string().trim().min(2).max(80),
  year: z.enum(['1', '2', '3', '4']),
  branch: z.enum(['CSE', 'ISE', 'ECE', 'MECH', 'CIVIL', 'EEE', 'OTHER']),
});

/**
 * Completes onboarding atomically: validates input server-side, writes the
 * profile, and flips the `onboarding` custom claim. The client cannot mark
 * itself onboarded without a valid profile. App Check enforced.
 */
export const completeOnboarding = onCall(
  { enforceAppCheck: true },
  async (request) => {
    if (request.app === undefined) {
      throw new HttpsError('failed-precondition', 'App Check required');
    }
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError('unauthenticated', 'Sign-in required');
    }

    const parsed = onboardingSchema.safeParse(request.data);
    if (!parsed.success) {
      throw new HttpsError('invalid-argument', 'Invalid profile data');
    }
    const { displayName, year, branch } = parsed.data;

    await admin.firestore().doc(`users/${uid}`).set(
      {
        displayName,
        year,
        branch,
        onboardingComplete: true,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    // Preserve existing role; only flip the onboarding claim.
    const user = await admin.auth().getUser(uid);
    await admin.auth().setCustomUserClaims(uid, {
      ...(user.customClaims ?? {}),
      onboarding: true,
    });

    return { success: true };
  },
);
