const GOOGLE_JWK_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';
const GOOGLE_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const FCM_SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';
const MAX_TOKENS_PER_REQUEST = 50;

let cachedJwks = null;
let cachedJwksExpiresAt = 0;

let cachedAccessToken = null;
let cachedAccessTokenExpiresAt = 0;

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  };
}

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'Content-Type': 'application/json',
      ...corsHeaders(),
    },
  });
}

function base64UrlEncodeBytes(bytes) {
  let binary = '';
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
}

function base64UrlEncodeJson(obj) {
  return base64UrlEncodeBytes(new TextEncoder().encode(JSON.stringify(obj)));
}

function base64UrlDecodeBytes(str) {
  const padded = str.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(str.length / 4) * 4, '=');
  const binary = atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

function pemToArrayBuffer(pem) {
  const normalized = pem
    .replace(/\\n/g, '\n')
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\s+/g, '');
  const binary = atob(normalized);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

async function getFirebaseJwks() {
  const now = Date.now();
  if (cachedJwks && now < cachedJwksExpiresAt) {
    return cachedJwks;
  }

  const res = await fetch(GOOGLE_JWK_URL);
  if (!res.ok) {
    throw new Error(`Failed to fetch Firebase JWKs (${res.status})`);
  }

  const cacheControl = res.headers.get('cache-control') || '';
  const maxAgeMatch = cacheControl.match(/max-age=(\d+)/);
  const maxAgeMs = maxAgeMatch ? parseInt(maxAgeMatch[1], 10) * 1000 : 3600 * 1000;

  const data = await res.json();
  cachedJwks = data.keys || [];
  cachedJwksExpiresAt = now + maxAgeMs;
  return cachedJwks;
}

async function verifyFirebaseIdToken(token, projectId) {
  const parts = token.split('.');
  if (parts.length !== 3) {
    throw new Error('Malformed JWT');
  }

  const [headerB64, payloadB64, sigB64] = parts;
  const header = JSON.parse(new TextDecoder().decode(base64UrlDecodeBytes(headerB64)));
  const payload = JSON.parse(new TextDecoder().decode(base64UrlDecodeBytes(payloadB64)));

  if (header.alg !== 'RS256' || !header.kid) {
    throw new Error('Unsupported JWT algorithm or missing kid');
  }

  const nowSec = Math.floor(Date.now() / 1000);
  if (payload.aud !== projectId) {
    throw new Error('Invalid token audience');
  }
  if (payload.iss !== `https://securetoken.google.com/${projectId}`) {
    throw new Error('Invalid token issuer');
  }
  if (typeof payload.exp !== 'number' || payload.exp <= nowSec) {
    throw new Error('Token expired');
  }
  if (!payload.sub || typeof payload.sub !== 'string') {
    throw new Error('Missing token subject');
  }

  const keys = await getFirebaseJwks();
  const jwk = keys.find((k) => k.kid === header.kid);
  if (!jwk) {
    throw new Error('Signing key not found');
  }

  const cryptoKey = await crypto.subtle.importKey(
    'jwk',
    jwk,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify'],
  );

  const signingInput = new TextEncoder().encode(`${headerB64}.${payloadB64}`);
  const signature = base64UrlDecodeBytes(sigB64);
  const valid = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', cryptoKey, signature, signingInput);
  if (!valid) {
    throw new Error('Invalid token signature');
  }

  return payload;
}

async function getGoogleAccessToken(env) {
  const nowSec = Math.floor(Date.now() / 1000);
  if (cachedAccessToken && nowSec < cachedAccessTokenExpiresAt - 60) {
    return cachedAccessToken;
  }

  const clientEmail = env.FCM_CLIENT_EMAIL;
  const privateKeyPem = env.FCM_PRIVATE_KEY;
  if (!clientEmail || !privateKeyPem) {
    throw new Error('Worker secrets FCM_CLIENT_EMAIL / FCM_PRIVATE_KEY are not configured');
  }

  const headerB64 = base64UrlEncodeJson({ alg: 'RS256', typ: 'JWT' });
  const claimB64 = base64UrlEncodeJson({
    iss: clientEmail,
    scope: FCM_SCOPE,
    aud: GOOGLE_TOKEN_URL,
    iat: nowSec,
    exp: nowSec + 3600,
  });

  const unsignedJwt = `${headerB64}.${claimB64}`;
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToArrayBuffer(privateKeyPem),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );

  const sigBuffer = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsignedJwt),
  );
  const assertion = `${unsignedJwt}.${base64UrlEncodeBytes(new Uint8Array(sigBuffer))}`;

  const tokenRes = await fetch(GOOGLE_TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }).toString(),
  });

  if (!tokenRes.ok) {
    const errText = await tokenRes.text();
    throw new Error(`OAuth token exchange failed (${tokenRes.status}): ${errText}`);
  }

  const tokenJson = await tokenRes.json();
  cachedAccessToken = tokenJson.access_token;
  cachedAccessTokenExpiresAt = nowSec + (tokenJson.expires_in || 3600);
  return cachedAccessToken;
}

function buildFcmMessage({ title, body, recipientToken, senderUid }) {
  return {
    message: {
      token: recipientToken,
      notification: {
        title,
        body,
      },
      data: {
        title,
        body,
        senderUid: senderUid || '',
        type: 'shopping_update',
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
      },
      android: {
        priority: 'HIGH',
        direct_boot_ok: true,
        notification: {
          channel_id: 'hatly_high_importance_channel',
          sound: 'default',
          notification_priority: 'PRIORITY_MAX',
        },
      },
    },
  };
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: corsHeaders() });
    }

    const url = new URL(request.url);
    if (request.method === 'GET' && url.pathname === '/health') {
      return jsonResponse({ ok: true, projectId: env.FIREBASE_PROJECT_ID || 'hatly-app-2026' });
    }

    if (request.method !== 'POST' || url.pathname !== '/send') {
      return jsonResponse({ error: 'Not found' }, 404);
    }

    const projectId = env.FIREBASE_PROJECT_ID || 'hatly-app-2026';

    // 1. Verify caller's Firebase Auth ID token
    const authHeader = request.headers.get('Authorization') || '';
    if (!authHeader.startsWith('Bearer ')) {
      return jsonResponse({ error: 'Missing Authorization Bearer token' }, 401);
    }
    const idToken = authHeader.slice(7).trim();

    let decoded;
    try {
      decoded = await verifyFirebaseIdToken(idToken, projectId);
    } catch (err) {
      return jsonResponse({ error: `Unauthorized: ${err.message}` }, 401);
    }

    // 2. Validate payload
    let payload;
    try {
      payload = await request.json();
    } catch {
      return jsonResponse({ error: 'Invalid JSON body' }, 400);
    }

    const title = typeof payload.title === 'string' ? payload.title.trim() : '';
    const body = typeof payload.body === 'string' ? payload.body.trim() : '';
    const rawTokens = Array.isArray(payload.recipientTokens) ? payload.recipientTokens : [];
    const recipientTokens = [...new Set(rawTokens.filter((t) => typeof t === 'string' && t.trim().length > 0))];

    if (!title || !body) {
      return jsonResponse({ error: 'title and body are required' }, 400);
    }
    if (recipientTokens.length === 0) {
      return jsonResponse({ error: 'recipientTokens must be a non-empty array' }, 400);
    }
    if (recipientTokens.length > MAX_TOKENS_PER_REQUEST) {
      return jsonResponse({ error: `Too many recipientTokens (max ${MAX_TOKENS_PER_REQUEST})` }, 400);
    }

    const senderUid = decoded.sub;

    // 3. Dispatch FCM HTTP v1 notifications using Worker secrets
    try {
      const accessToken = await getGoogleAccessToken(env);
      const endpoint = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;

      const statuses = await Promise.all(
        recipientTokens.map(async (recipientToken) => {
          const res = await fetch(endpoint, {
            method: 'POST',
            headers: {
              Authorization: `Bearer ${accessToken}`,
              'Content-Type': 'application/json',
            },
            body: JSON.stringify(buildFcmMessage({ title, body, recipientToken, senderUid })),
          });
          return res.status;
        }),
      );

      const sent = statuses.filter((s) => s >= 200 && s < 300).length;
      const failed = statuses.length - sent;
      return jsonResponse({ sent, failed, statuses });
    } catch (err) {
      return jsonResponse({ error: `Push dispatch failed: ${err.message}` }, 500);
    }
  },
};
