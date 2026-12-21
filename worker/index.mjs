import prompts from './shipping.json' with { type: 'json' };

const model = '@cf/google/gemma-4-26b-a4b-it';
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
  const arabic = /[ء-ي]/u.test(body.prompt) ||
    (body.locale === 'ar' && !/[a-z]/i.test(body.prompt));
  const messages = [...prompts[arabic ? 'ar' : 'en']];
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

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const origin = request.headers.get('origin');
    const headers = { Vary: 'Origin' };
    // Android does not send Origin. Only explicitly allowed web builds get CORS.
    if (origin) {
      if (!/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin) &&
          origin !== env.WEB_ORIGIN && origin !== url.origin) return json({}, 403);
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

    const messages = messagesFor(await readBody(request).catch(() => null));
    if (!messages) return json({}, 400, headers);

    try {
      const key = request.headers.get('CF-Connecting-IP') || 'unknown';
      if (!(await env.PER_CLIENT.limit({ key })).success ||
          !(await env.PER_SITE.limit({ key: 'masar' })).success) {
        return json({}, 429, headers);
      }
      const result = await env.AI.run(model, {
        messages, max_completion_tokens: 600, temperature: 0.1, stream: false,
      });
      const choice = result?.choices?.[0];
      const reply = choice?.message?.content ?? result?.response;
      if (choice?.finish_reason === 'length' || !validText(reply, 3000)) {
        return json({}, 422, headers);
      }
      return json({ reply: reply.trim() }, 200, headers);
    } catch (error) {
      // Never echo provider diagnostics, prompts or account details.
      const quota = error?.status === 429 || /quota|rate limit|daily limit/i.test(error?.message ?? '');
      return json({}, quota ? 429 : 503, headers);
    }
  },
};
