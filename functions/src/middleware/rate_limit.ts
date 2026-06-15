import * as admin from 'firebase-admin';
import { HttpsError } from 'firebase-functions/v2/https';

/**
 * Server-side per-user sliding-window rate limit. Cloud Functions have no
 * built-in per-user throttle, so we track a counter document transactionally.
 * Mitigates automation, API abuse, and content-spam from the threat model.
 */
export async function enforceRateLimit(
  uid: string,
  action: string,
  maxPerWindow: number,
  windowMs: number,
): Promise<void> {
  const ref = admin.firestore().doc(`rate_limits/${uid}_${action}`);
  const now = Date.now();

  await admin.firestore().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const data = snap.data() as { windowStart?: number; count?: number } | undefined;
    const windowStart = data?.windowStart ?? 0;
    const count = data?.count ?? 0;

    if (now - windowStart > windowMs) {
      tx.set(ref, { windowStart: now, count: 1 });
      return;
    }
    if (count >= maxPerWindow) {
      throw new HttpsError('resource-exhausted', 'Rate limit exceeded');
    }
    tx.update(ref, { count: count + 1 });
  });
}
