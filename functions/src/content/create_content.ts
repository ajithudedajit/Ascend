import * as admin from 'firebase-admin';
import { onCall } from 'firebase-functions/v2/https';

import { assertAppCheck, assertRole } from '../middleware/guards';
import { enforceRateLimit } from '../middleware/rate_limit';
import { createContentSchema } from './schemas';

const OPPORTUNITY_COLLECTIONS = ['internships', 'hackathons', 'certifications'];
const DOCUMENT_COLLECTIONS = ['notes', 'pyqs'];

/**
 * Single entry point for all privileged content writes. The client NEVER
 * writes content collections directly. Enforces App Check + admin role +
 * rate limit, validates per-collection schema, normalizes search fields, and
 * stamps server-controlled metadata (createdBy, createdAt, moderation flags).
 */
export const createContent = onCall({ enforceAppCheck: true }, async (request) => {
  assertAppCheck(request);
  const uid = assertRole(request, ['admin', 'superadmin']);
  await enforceRateLimit(uid, 'createContent', 60, 60 * 1000); // 60/min

  const { collection, data } = createContentSchema.parse(request.data);

  const doc: Record<string, unknown> = {
    ...data,
    createdBy: uid,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  if ('title' in data && typeof data.title === 'string') {
    doc.titleLower = data.title.toLowerCase();
  }

  if (OPPORTUNITY_COLLECTIONS.includes(collection)) {
    doc.isActive = true;
    if ('deadline' in data && data.deadline) {
      doc.deadline = admin.firestore.Timestamp.fromDate(new Date(data.deadline));
    }
  }
  if (DOCUMENT_COLLECTIONS.includes(collection)) {
    doc.isApproved = false;
  }

  const ref = await admin.firestore().collection(collection).add(doc);
  return { id: ref.id };
});
