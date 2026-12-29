import { introduction } from './introductions.mjs';
import prompts from './shipping.json' with { type: 'json' };

const model = '@cf/google/gemma-4-26b-a4b-it';
const fallbackModel = '@cf/mistralai/mistral-small-3.1-24b-instruct';
const maxBytes = 32768;

const json = (data, status = 200, headers = {}) => Response.json(data, {
  status,
  headers: { 'Cache-Control': 'no-store', ...headers },
});

function validText(value, max) {
  return typeof value === 'string' && value.length <= max && value.trim().length > 0;
}

// Accept only conversation pairs. The server owns roles, model and instructions.
function messagesFor(body) {
  if (!validText(body?.prompt, 1200) || !['ar', 'en'].includes(body.locale) ||
      !Array.isArray(body.history) || body.history.length > 3) return null;
  // Spoken names can use another script. Honor the user's explicit voice choice.
  const voice = body.mode === 'voice';
  const arabic = voice ? body.locale === 'ar' : /[ء-ي]/u.test(body.prompt) ||
    (body.locale === 'ar' && !/[a-z]/i.test(body.prompt));
  const language = arabic ? 'ar' : 'en';
  const messages = [...prompts[voice ? 'voice_' + language : language]];
  for (const item of body.history) {
    if (!validText(item?.question, 1200) || !validText(item?.answer, 3000)) return null;
    messages.push({ role: 'user', content: item.question },
      { role: 'assistant', content: item.answer });
  }
  return [...messages, { role: 'user', content: body.prompt.trim() }];
}

async function readBody(request) {
  if (!request.body || Number(request.headers.get('content-length')) > maxBytes) return null;
  let total = 0;
  const chunks = [];
  for await (const chunk of request.body) {
    total += chunk.length;
    if (total > maxBytes) return null;
    chunks.push(chunk);
  }
  return JSON.parse(await new Blob(chunks).text());
}

// Workers AI can return a chat completion or a plain response field.
// Only use final answer text. Never expose partial or reasoning-only responses.
function finalText(result) {
  const choice = result?.choices?.[0];
  const reason = choice?.finish_reason ?? result?.finish_reason;
  if (choice?.message?.refusal || ['content_filter', 'refusal', 'safety'].includes(reason)) {
    return { blocked: true };
  }
  if (reason && !['stop', 'end_turn', 'eos'].includes(reason)) return {};
  const content = choice?.message?.content ?? result?.response;
  const text = Array.isArray(content)
    ? content.filter(part => part?.type === 'text' && typeof part.text === 'string')
      .map(part => part.text).join('')
    : content;
  return validText(text, 3000) && !/<\/?think>/i.test(text) ? { reply: text.trim() } : {};
}

// Both providers share a budget below Laravel's 18 s request timeout.
// A timed out inference may still finish, but its output is never used.
const timedOut = Symbol('timedOut');
async function withinBudget(run, milliseconds) {
  if (milliseconds <= 0) return timedOut;
  let timer;
  try {
    return await Promise.race([
      run(),
      new Promise(resolve => { timer = setTimeout(() => resolve(timedOut), milliseconds); }),
    ]);
  } finally {
    clearTimeout(timer);
  }
}

function isQuota(error) {
  return error?.status === 429 || /quota|rate limit|daily limit/i.test(error?.message ?? '');
}

async function generate(ai, messages) {
  const primaryMs = 8000;
  const backupMs = 5000;
  const deadline = Date.now() + primaryMs + backupMs;
  let primary;
  try {
    primary = await withinBudget(() => ai.run(model, {
      messages, max_completion_tokens: 600, temperature: 0.1, stream: false,
      chat_template_kwargs: { enable_thinking: false },
    }), primaryMs);
  } catch (error) {
    // Keep provider limits and safety decisions intact.
    if (isQuota(error) || (error?.status && error.status < 500) ||
        /safety|content.filter|blocked|refusal/i.test(error?.message ?? '')) throw error;
    primary = null;
  }
  const answer = primary === timedOut ? {} : finalText(primary);
  if (answer.reply || answer.blocked) return { ...answer, provider: 'gemma' };
  const backup = await withinBudget(() => ai.run(fallbackModel, {
    messages, max_tokens: 420, temperature: 0.1, stream: false,
  }), Math.min(backupMs, deadline - Date.now()));
  if (backup === timedOut) return { timeout: true };
  return { ...finalText(backup), provider: 'mistral' };
}

// Laravel signs a pseudonym derived from its authenticated principal. Ignore
// client-supplied identity, expired signatures and unconfigured deployments.
async function quotaKey(headers, secret) {
  const ip = headers.get('CF-Connecting-IP') || 'unknown';
  const proxy = headers.get('X-Masar-Quota');
  if (!proxy || typeof secret !== 'string' || secret.length < 32) return ip;
  const match = /^(\d{10})\.([a-f0-9]{64})\.([a-f0-9]{64})$/.exec(proxy);
  if (!match || Math.abs(Date.now() / 1000 - Number(match[1])) > 60) return ip;
  const [, timestamp, account, signature] = match;
  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', encoder.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['verify']);
  const bytes = Uint8Array.from(signature.match(/../g), pair => parseInt(pair, 16));
  const verified = await crypto.subtle.verify('HMAC', key, bytes,
    encoder.encode('quota:' + timestamp + '.' + account));
  return verified ? 'account:' + account : ip;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const origin = request.headers.get('origin');
    const headers = { Vary: 'Origin' };
    // Android does not send Origin. Only explicitly allowed web builds get CORS.
    if (origin) {
      if (!/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin) &&
          origin !== 'https://masar.mshwaar.cloud' && origin !== env.WEB_ORIGIN && origin !== url.origin) return json({}, 403);
      headers['Access-Control-Allow-Origin'] = origin;
    }
    if (url.pathname !== '/chat') return json({}, 404, headers);
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: {
        ...headers, 'Access-Control-Allow-Methods': 'POST',
        'Access-Control-Allow-Headers': 'Content-Type',
      } });
    }
    if (request.method !== 'POST') return json({}, 405, headers);
    if (request.headers.get('content-type')?.split(';')[0].trim() !== 'application/json') {
      return json({}, 415, headers);
    }

    const body = await readBody(request).catch(() => null);
    const messages = messagesFor(body);
    if (!messages) return json({}, 400, headers);

    try {
      const key = await quotaKey(request.headers, env.MASAR_AI_PROXY_TOKEN);
      if (!(await env.PER_CLIENT.limit({ key })).success ||
          !(await env.PER_SITE.limit({ key: 'masar' })).success) {
        return json({}, 429, headers);
      }
      const direct = introduction(messages.at(-1).content, body.mode === 'voice' ? body.locale : undefined);
      if (direct) return json({ reply: direct }, 200, headers);

      const { reply, provider, blocked, timeout } = await generate(env.AI, messages);
      if (timeout) return json({ error: 'timeout' }, 504, headers);
      if (!reply) return json({ error: blocked ? 'blocked' : 'no_complete_reply' }, 422, headers);
      return json({ reply }, 200, { ...headers, 'X-Masar-Model': provider });
    } catch (error) {
      // Never echo provider diagnostics, prompts or account details.
      return json({}, isQuota(error) ? 429 : 503, headers);
    }
  },
};
