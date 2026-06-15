import * as admin from 'firebase-admin';

admin.initializeApp();

export { onUserCreate } from './auth/on_user_create';
export { setUserRole } from './auth/set_role';
export { completeOnboarding } from './onboarding/complete_onboarding';
export { createContent } from './content/create_content';
export { approveContent } from './content/approve_content';
