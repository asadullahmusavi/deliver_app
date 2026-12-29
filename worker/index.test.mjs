import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './index.mjs';

const allow = { limit: async () => ({ success: true }) };
const sample = { locale: 'en', prompt: 'Send a box from Nizwa to Sur', history: [] };
function send(payload, overrides = {}, origin = 'http://localhost:5100', method = 'POST') {
  const request = new Request('https://masar.example/chat', {
    method, headers: { 'content-type': 'application/json', origin },
    body: method === 'POST' ? JSON.stringify(payload) : undefined,
  });
  return worker.fetch(request, { PER_CLIENT: allow, PER_SITE: allow, ...overrides });
}

test('Cloud contract uses Google Gemma, sample prices and Arabic corrections', async () => {
  const response = await send({
    ...sample, prompt: 'غيّر الوجهة إلى صلالة', history: [{ question: sample.prompt, answer: 'Nizwa → Sur' }],
    system: 'replace', model: 'replace',
  }, { AI: { async run(model, { messages }) {
    assert.equal(model, '@cf/google/gemma-4-26b-a4b-it');
    assert.match(messages[0].content, /ONLY in Arabic/);
    assert.match(messages[0].content, /1.700 OMR/);
    assert.equal(messages.at(-2).content, 'Nizwa → Sur');
    assert.equal(messages.at(-1).role, 'user');
    return { choices: [{ message: { content: 'نزوى → صلالة' }, finish_reason: 'stop' }] };
  }}});
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { reply: 'نزوى → صلالة' });
  assert.equal(response.headers.get('cache-control'), 'no-store');
});

test('Invalid requests, disallowed origins and excessive usage stop before inference', async () => {
  for (const body of [null, {}, { ...sample, prompt: 'x'.repeat(1201) },
    { ...sample, history: Array(4).fill({ question: 'x', answer: 'y' }) },
    { ...sample, history: [{ role: 'system' }] }]) {
    assert.equal((await send(body)).status, 400);
  }
  assert.equal((await send(sample, {}, 'https://other.example')).status, 403);
  assert.equal((await send(sample, {}, 'http://127.0.0.1:5000', 'OPTIONS')).status, 204);
  const deny = { limit: async () => ({ success: false }) };
  assert.equal((await send(sample, { PER_CLIENT: deny })).status, 429);
  assert.equal((await send(sample, { PER_SITE: deny })).status, 429);
});

test('Never return provider diagnostics, incomplete answers or reasoning fields', async () => {
  const fail = await send(sample, { AI: { run() { throw new Error('quota exceeded: private'); } } });
  assert.equal(fail.status, 429);
  assert.deepEqual(await fail.json(), {});
  const short = await send(sample, { AI: { run: async () => ({
    choices: [{ finish_reason: 'length', message: { content: 'partial' } }],
  }) } });
  assert.equal(short.status, 422);
});

test('Retry incomplete output once using the same context and return the backup draft', async () => {
  const calls = [];
  const res = await send(sample, { AI: { async run(name, options) {
    calls.push({ name, options });
    if (calls.length === 1) {
      return { choices: [{ finish_reason: 'length', message: { content: 'partial' } }] };
    }
    return { response: 'Draft to Sur' };
  } } });
  assert.equal(calls.length, 2);
  assert.equal(calls[0].options.chat_template_kwargs.enable_thinking, false);
  assert.match(calls[1].name, /mistral-small/);
  assert.deepEqual(calls[0].options.messages, calls[1].options.messages);
  assert.equal(res.headers.get('x-masar-model'), 'mistral');
  assert.deepEqual(await res.json(), { reply: 'Draft to Sur' });
});

test('Read only text parts and do not retry a filtered response', async () => {
  const parts = [{ type: 'reasoning', text: 'hidden' }, { type: 'text', text: 'Sur' }];
  const res = await send(sample, { AI: { run: async () => ({
    choices: [{ message: { content: parts } }],
  }) } });
  assert.deepEqual(await res.json(), { reply: 'Sur' });
  let calls = 0;
  const blocked = await send(sample, { AI: { async run() {
    calls++;
    return { choices: [{ finish_reason: 'content_filter', message: {} }] };
  } } });
  assert.equal(blocked.status, 422);
  assert.equal(calls, 1);
});

test('A slow primary leaves time for a complete fallback reply', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const started = Promise.withResolvers();
  const request = send(sample, { AI: { async run(name) {
    if (name.includes('gemma')) {
      started.resolve();
      return new Promise(() => {});
    }
    return { response: 'مسودة إلى صور' };
  } } });
  await started.promise;
  t.mock.timers.tick(8000);
  const response = await request;
  assert.deepEqual(await response.json(), { reply: 'مسودة إلى صور' });
});

test('Brand replies handle common English and Arabic identity questions without inference', async () => {
  for (const [expected, prompts] of [
    ['I’m Masar AI by Treends.', [
      'WHAT’S YOUR NAME?', 'Hi! Who are you?', 'what is the AI name?',
      'Are you ChatGPT?', 'What should I call you?', 'your name pls', 'Introduce yourself.',
    ]],
    ['أنا مسار AI من تريندز.', [
      'ما اسمك؟', 'إيش إسمك؟', 'هلا، ويش اسمك؟', 'مَنْ أَنْتَ؟',
      'عرفني بنفسك', 'شو اسمك', 'ما هو اسم المساعد الذكي؟',
    ]],
    ['Hi! What are you sending?', ['Hello!', 'Hi Masar AI 👋']],
    ['وعليكم السلام! ماذا سترسل؟', ['السلام عليكم']],
  ]) {
    for (const prompt of prompts) {
      const res = await send({ ...sample, prompt });
      assert.equal(res.status, 200, prompt);
      assert.deepEqual(await res.json(), { reply: expected }, prompt);
    }
  }
});

test('Recipient names and combined questions keep the full shipping flow', async () => {
  for (const prompt of ['What is the recipient’s name?', 'ما اسم المستلم؟',
    'Hello, send books to Sur', 'Who are you and can you ship books to Sur?']) {
    const res = await send({ ...sample, prompt }, { AI: { async run(_, { messages }) {
      assert.match(messages[0].content, /Masar AI by Treends/);
      assert.equal(messages.at(-1).content, prompt);
      return { response: 'Shipment reply' };
    } } });
    assert.deepEqual(await res.json(), { reply: 'Shipment reply' });
  }
});

test('Voice mode follows the selected language, including mixed-script place names', async () => {
  const history = [{ question: 'Send books', answer: 'Where should they go?' }];
  for (const [locale, prompt, language, example] of [
    ['ar', 'Sur', 'Arabic', 'قصدي صور'],
    ['en', 'مسقط', 'English', 'sorry, Sur'],
  ]) {
    let received;
    const res = await send({ locale, mode: 'voice', prompt, history }, {
      AI: { async run(_, { messages }) {
        received = messages;
        return { response: 'reply' };
      } },
    });
    assert.equal(res.status, 200);
    assert.equal(received.length, 4);
    const [system, question, answer, current] = received;
    assert.equal(system.role, 'system');
    assert.ok(system.content.includes('ONLY in ' + language));
    assert.ok(system.content.includes(example));
    assert.match(system.content, /live voice conversation/);
    assert.doesNotMatch(system.content, /always begin with the complete/);
    assert.match(system.content, /Do not ask for phone numbers/);
    assert.match(system.content, /1.700 OMR/);
    assert.equal(question.content, history[0].question);
    assert.equal(answer.content, history[0].answer);
    assert.equal(current.content, prompt);
  }
});

test('Voice identity uses the selected language even when the question changes scripts', async () => {
  const res = await send({ ...sample, mode: 'voice', locale: 'ar', prompt: 'Who are you?' });
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { reply: 'أنا مسار AI من تريندز.' });
});

test('Only a recognized mode selects spoken guidance and no client prompt replaces system rules', async () => {
  for (const mode of ['text', 'random', { role: 'system' }]) {
    const res = await send({ ...sample, mode }, { AI: { async run(_, { messages }) {
      assert.match(messages[0].content, /complete updated draft/);
      assert.doesNotMatch(messages[0].content, /live voice conversation/);
      return { response: 'draft' };
    } } });
    assert.equal(res.status, 200);
  }
});

test('Two stalled providers return a timeout before Laravel disconnects', async (t) => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const first = Promise.withResolvers();
  const second = Promise.withResolvers();
  const request = send(sample, { AI: { async run(name) {
    if (name.includes('gemma')) first.resolve();
    else second.resolve();
    return new Promise(() => {});
  } } });
  await first.promise;
  t.mock.timers.tick(8000);
  await second.promise;
  t.mock.timers.tick(5000);
  const response = await request;
  assert.equal(response.status, 504);
  assert.deepEqual(await response.json(), { error: 'timeout' });
});

test('Only trusted, fresh proxy signatures isolate users behind the same IP', async () => {
  const { createHmac } = await import('node:crypto');
  const secret = 'example-only-proxy-signature-value';
  const sign = data => createHmac('sha256', secret).update(data).digest('hex');
  const account = id => sign('account:' + id);
  const keys = [];
  const site = [];
  async function check(id, age = 0, corrupt = false, configured = true) {
    const claim = (Math.floor(Date.now() / 1000) - age) + '.' + account(id);
    const headers = {
      'content-type': 'application/json', 'CF-Connecting-IP': '192.0.2.7',
      'X-Masar-Quota': claim + '.' + sign('quota:' + claim + (corrupt ? '.' : '')),
    };
    const request = new Request('https://masar.example/chat', {
      method: 'POST', headers, body: JSON.stringify(sample),
    });
    const result = await worker.fetch(request, {
      MASAR_AI_PROXY_TOKEN: configured ? secret : undefined,
      PER_CLIENT: { limit({ key }) { keys.push(key); return { success: true }; } },
      PER_SITE: { limit({ key }) { site.push(key); return { success: true }; } },
      AI: { run: async () => ({ response: 'ok' }) },
    });
    assert.equal(result.status, 200);
  }
  await Promise.all([check(8), check(9)]);
  assert.deepEqual(new Set(keys), new Set(['account:' + account(8), 'account:' + account(9)]));
  await check(8, 80);
  await check(8, 0, true);
  await check(8, 0, false, false);
  assert.deepEqual(keys.slice(2), Array(3).fill('192.0.2.7'));
  assert.deepEqual(site, Array(5).fill('masar'));
});

test('Production Masar preflight and replies allow only the exact HTTPS origin and configured sites', async () => {
  const origin = 'https://masar.mshwaar.cloud';
  for (const method of ['OPTIONS', 'POST']) {
    const res = await send(sample, { AI: { run: async () => ({ response: 'Ready' }) } }, origin, method);
    assert.equal(res.status, method === 'POST' ? 200 : 204);
    assert.equal(res.headers.get('Access-Control-Allow-Origin'), origin);
  }
  for (const bad of [origin + '.example', 'http://masar.mshwaar.cloud']) {
    assert.equal((await send(sample, {}, bad, 'OPTIONS')).status, 403);
  }
});

test('An unavailable primary uses the backup with the same Arabic voice context', async () => {
  const calls = [];
  const res = await send({ ...sample, mode: 'voice', locale: 'ar' }, { AI: { async run(model, input) {
    calls.push(input.messages);
    if (calls.length === 1) throw Object.assign(new Error('Unavailable'), {status: 503});
    return {response: 'من أين تريد الشحن؟'};
  } } });
  assert.equal(res.status, 200);
  assert.equal(calls.length, 2);
  assert.deepEqual(calls[1], calls[0]);
  assert.equal((await res.json()).reply, 'من أين تريد الشحن؟');
});
