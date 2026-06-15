import * as admin from 'firebase-admin';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { z } from 'zod';

import { assertAppCheck, assertRole } from '../middleware/guards';

const approveSchema = z.object({
  collection: z.enum(['notes', 'pyqs', 'experiences']),
  id: z.string().min(1),
  approved: z.boolean(),
});

/**
 * Moderation gate. Moderators and above can approve/unapprove user-visible
 * content. Enforced server-side; the client cannot flip isApproved directly.
 */
export const approveContent = onCall({ enforceAppCheck: true }, async (request) => {
  assertAppCheck(request);
  assertRole(request, ['moderator', 'admin', 'superadmin']);

  const parsed = approveSchema.safeParse(request.data);
  if (!parsed.success) {
    throw new HttpsError('invalid-argument', 'Invalid approval data');
  }
  const { collection, id, approved } = parsed.data;

  await admin.firestore().collection(collection).doc(id).set(
    {
      isApproved: approved,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true },
  );
  return { success: true };
});
