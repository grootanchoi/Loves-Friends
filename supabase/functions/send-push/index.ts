// Supabase Edge Function: send-push
// Invoked by Supabase Database Webhooks on INSERT into `lf_messages` or `lf_matches`.
// Respects blocks (`lf_blocks`) and user notification preferences (`lf_notification_settings`),
// including hiding message previews on lock screen by default.
//
// Deploy:
//   supabase functions deploy send-push --no-verify-jwt
// Required secrets:
//   FCM_SERVICE_ACCOUNT_JSON. Apply supabase/deploy/push.sql first.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

import { JWT } from 'npm:google-auth-library@11.4.1';

let client: JWT | undefined;
async function credentials() {
  const raw = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');
  if (!raw) throw new Error('Missing Firebase credentials');
  const {project_id, client_email, private_key} = JSON.parse(raw);
  if (!project_id || !client_email || !private_key) throw new Error('Invalid Firebase credentials');
  client ??= new JWT({
    email: client_email,
    key: private_key,
    scopes: ['https://www.googleapis.com/auth/firebase.messaging'],
  });
  const {token} = await client.getAccessToken();
  if (!token) throw new Error('Missing OAuth token');
  return {projectId: project_id as string, token};
}

interface WebhookPayload {
  type: 'INSERT';
  table: 'lf_messages' | 'lf_matches';
  record: Record<string, unknown>;
}

async function sendFcmMessage(
  projectId: string,
  accessToken: string,
  token: string,
  title: string,
  body: string,
  data: Record<string, string>,
) {
  const url = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;
  const response = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      message: {
        token,
        notification: { title, body },
        data,
        android: {
          priority: 'high',
          notification: { channel_id: 'love_and_friend_default' },
        },
        apns: {
          payload: { aps: { sound: 'default' } },
        },
      },
    }),
  });
  return response.ok;
}

Deno.serve(async (req: Request) => {
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405 });
  }

  const candidate = req.headers.get('x-webhook-secret');
  if (!candidate || candidate.length !== 72) return new Response('Unauthorized', {status:401});
  const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: {persistSession:false,autoRefreshToken:false},
  });
  const check = await admin.rpc('lf_check_hook', {candidate});
  if (check.error || check.data !== true) return new Response('Unauthorized', {status:401});
  if (!Deno.env.get('FCM_SERVICE_ACCOUNT_JSON')) {
    return Response.json({error: 'Missing push configuration'}, {status:503});
  }
  const payload = (await req.json()) as WebhookPayload;
  if (payload.type !== 'INSERT') return new Response('Invalid type', {status:400});
  const notifications: Array<{
    recipientId: string;
    peerId: string;
    kind: 'message' | 'match';
    rawBody?: string;
  }> = [];

  if (payload.table === 'lf_messages') {
    const sender = String(payload.record.sender ?? '');
    const recipient = String(payload.record.recipient ?? '');
    const body = String(payload.record.body ?? '');
    if (sender && recipient) {
      notifications.push({ recipientId: recipient, peerId: sender, kind: 'message', rawBody: body });
    }
  } else if (payload.table === 'lf_matches') {
    const a = String(payload.record.a ?? '');
    const b = String(payload.record.b ?? '');
    if (a && b) {
      notifications.push({ recipientId: a, peerId: b, kind: 'match' });
      notifications.push({ recipientId: b, peerId: a, kind: 'match' });
    }
  }

  let failed = 0;
  let sentCount = 0;
  for (const item of notifications) {
    // 1. Respect blocks in both directions
    const { data: blockRows, error: blockError } = await admin
      .from('lf_blocks')
      .select('blocker')
      .or(
        `and(blocker.eq.${item.recipientId},blocked.eq.${item.peerId}),and(blocker.eq.${item.peerId},blocked.eq.${item.recipientId})`,
      )
      .limit(1);
    if (blockError || !blockRows || blockRows.length > 0) continue;

    // 2. Check recipient's notification preferences
    const { data: prefs, error: prefsError } = await admin
      .from('lf_notification_settings')
      .select('notify_matches,notify_messages,hide_message_preview')
      .eq('user_id', item.recipientId)
      .maybeSingle();

    if (prefsError) continue;
    const notifyMatches = prefs?.notify_matches ?? true;
    const notifyMessages = prefs?.notify_messages ?? true;
    const hidePreview = prefs?.hide_message_preview ?? true;

    if (item.kind === 'match' && !notifyMatches) continue;
    if (item.kind === 'message' && !notifyMessages) continue;

    // 3. Look up sender name and recipient device tokens
    const [{ data: peerProfile }, { data: devices }] = await Promise.all([
      admin.from('lf_profiles').select('name').eq('id', item.peerId).maybeSingle(),
      admin.from('lf_devices').select('token').eq('user_id', item.recipientId),
    ]);
    if (!devices || devices.length === 0) continue;

    const peerName = (peerProfile?.name as string | undefined) ?? 'Love & Friend';
    const title = item.kind === 'match' ? 'Hai bạn đã tương hợp!' : peerName;
    const body =
      item.kind === 'match'
        ? `Bạn và ${peerName} đã thích nhau.`
        : hidePreview
        ? 'Bạn có tin nhắn mới.'
        : (item.rawBody ?? 'Bạn có tin nhắn mới.').slice(0, 120);

    let auth;
    try {
      auth = await credentials();
    } catch {
      return Response.json({ error: 'Firebase authentication failed' }, { status: 502 });
    }
    for (const device of devices) {
      const ok = await sendFcmMessage(
        auth.projectId,
        auth.token,
        String(device.token),
        title,
        body,
        { type: item.kind, peer_id: item.peerId },
      );
      if (ok) sentCount++;
      else failed++;
    }
  }

  return new Response(JSON.stringify({ sent: sentCount, failed }), {
    status: failed ? 502 : 200,
    headers: { 'Content-Type': 'application/json' },
  });
});
