import { CallableRequest, HttpsError } from 'firebase-functions/v2/https';

/** Asserts the request carries a valid App Check token. */
export function assertAppCheck(request: CallableRequest): void {
  if (request.app === undefined) {
    throw new HttpsError('failed-precondition', 'App Check required');
  }
}

/** Asserts the caller is authenticated and holds one of the allowed roles. */
export function assertRole(
  request: CallableRequest,
  allowed: readonly string[],
): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign-in required');
  const role = request.auth?.token.role as string | undefined;
  if (!role || !allowed.includes(role)) {
    throw new HttpsError('permission-denied', 'Insufficient role');
  }
  return uid;
}
