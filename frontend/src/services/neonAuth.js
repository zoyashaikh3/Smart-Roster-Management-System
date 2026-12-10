import { createAuthClient } from '@neon/auth';
import { BetterAuthReactAdapter } from '@neon/auth/react/adapters';

const PROD_NEON_AUTH_URL = 'https://ep-quiet-art-bi7vfspv.neonauth.c-5.ap-southeast-1.aws.neon.tech/neondb/auth';
const NEON_AUTH_URL = import.meta.env.VITE_NEON_AUTH_URL || (import.meta.env.PROD ? PROD_NEON_AUTH_URL : '');

export const neonAuthClient = NEON_AUTH_URL
  ? createAuthClient(NEON_AUTH_URL, {
      adapter: BetterAuthReactAdapter(),
    })
  : null;
