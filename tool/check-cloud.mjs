// Use only synthetic data. Each of the two requests can use up to two inferences.
const url = new URL(process.argv[2]);
if (url.protocol !== 'https:' || !url.hostname.endsWith('.workers.dev')) {
  throw new Error('Paste the HTTPS workers.dev address printed by Wrangler.');
}
const origin = process.argv.includes('--production') ? 'https://masar.mshwaar.cloud' : null;
if (origin) {
  const preflight = await fetch(new URL('/chat', url), {
    method: 'OPTIONS', redirect: 'error', signal: AbortSignal.timeout(15000),
    headers: { Origin: origin, 'Access-Control-Request-Method': 'POST',
      'Access-Control-Request-Headers': 'content-type' },
  });
  if (!preflight.ok || preflight.headers.get('access-control-allow-origin') !== origin ||
      !/post/i.test(preflight.headers.get('access-control-allow-methods') ?? '') ||
      !/content-type/i.test(preflight.headers.get('access-control-allow-headers') ?? '')) {
    throw new Error('Production Masar web preflight failed. Deploy the updated Worker.');
  }
}
const history = [];
const brandOnly = process.argv.includes('--brand');
const voice = process.argv.includes('--voice');
// Mixed-script names verify that the deployed Worker honors the voice locale.
const checks = brandOnly && voice ? [
  ['en', 'ما اسمك؟', 'I’m Masar AI by Treends.'],
  ['ar', 'Who are you?', 'أنا مسار AI من تريندز.'],
] : brandOnly ? [
  ['en', 'What is your name?', 'I’m Masar AI by Treends.'],
  ['ar', 'ويش اسمك؟', 'أنا مسار AI من تريندز.'],
] : [
  ['en', 'Draft a shipment of books from Nizwa to Sur.'],
  ['ar', 'غيّر الوجهة إلى صلالة وأجب بالعربية.'],
];
for (const [locale, prompt, expected] of checks) {
  const response = await fetch(new URL('/chat', url), {
    method: 'POST', redirect: 'error', signal: AbortSignal.timeout(45000),
    headers: { 'content-type': 'application/json', ...(origin ? { Origin: origin } : {}) },
    body: JSON.stringify({ prompt, locale, history, ...(voice ? { mode: 'voice' } : {}) }),
  });
  if (!response.ok) throw new Error('Masar AI returned HTTP ' + response.status);
  if (origin && response.headers.get('access-control-allow-origin') !== origin) {
    throw new Error('Production Masar origin missing from chat response');
  }
  const { reply } = await response.json();
  if (!reply?.trim()) throw new Error('Empty reply');
  if (expected && reply !== expected) throw new Error('Unexpected brand reply for ' + locale);
  console.log(response.headers.get('x-masar-model') ?? 'Masar', reply);
  history.push({ question: prompt, answer: reply });
}
