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
