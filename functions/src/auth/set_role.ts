import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';

const roleGrantSchema = z.object({
  uid: z.string().min(1),
  role: z.enum(['student', 'moderator', 'admin', 'superadmin']),
});

/**
 * Privileged role assignment. Callable, but re-verifies the CALLER's claim
 * server-side and requires App Check. Never trust client-supplied role info.
 */
export const setUserRole = onCall({ enforceAppCheck: true }, async (request) => {
  if (request.app === undefined) {
    throw new HttpsError('failed-precondition', 'App Check required');
  }
  if (request.auth?.token.role !== 'superadmin') {
    throw new HttpsError('permission-denied', 'Only superadmin may assign roles');
  }

  const { uid, role } = roleGrantSchema.parse(request.data);
  await admin.auth().setCustomUserClaims(uid, { role });
  return { success: true };
});
