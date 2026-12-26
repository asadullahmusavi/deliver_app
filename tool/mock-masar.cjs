// Chrome smoke test only. Bind to loopback and accept one synthetic login.
const { createServer } = require('node:http');
const { once } = require('node:events');

const port = 8000;
const origin = `http://127.0.0.1:${port}`;
const credentials = { email_or_username: 'chrome-test', password: 'BrowserTest42' };
const token = '1|local-smoke-session';

async function start(clientOrigin) {
  const calls = [];
  const server = createServer(async (request, response) => {
    const { method, headers } = request;
    const { pathname } = new URL(request.url, origin);
    calls.push(method + ' ' + pathname);
    const send = (status, body) => {
      response.writeHead(status, { 'Content-Type': 'application/json' });
      response.end(JSON.stringify(body));
    };

    if (headers.origin !== clientOrigin) return send(403);
    response.setHeader('Access-Control-Allow-Origin', clientOrigin);
    response.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    response.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    response.setHeader('Cache-Control', 'no-store');
    if (method === 'OPTIONS') return send(204);

    if (method === 'POST' && pathname === '/api/v1/masar/login') {
      let raw = '';
      for await (const chunk of request) raw += chunk;
      let input;
      try { input = JSON.parse(raw); } catch { return send(400); }
      if (headers.authorization || input?.email_or_username !== credentials.email_or_username ||
          input?.password !== credentials.password) return send(401);
      return send(200, { token, token_type: 'Bearer' });
    }
    if (headers.authorization !== 'Bearer ' + token) return send(401);

    switch (method + ' ' + pathname) {
      case 'GET /api/v1/masar/notifications':
      case 'GET /api/v1/masar/announcements':
        return send(200, { items: [] });
      case 'GET /api/v1/masar/branches':
        return send(200, { branches: [] });
      case 'GET /api/v1/masar/me':
        return send(200, { name: 'Chrome Customer', cod_enabled: false });
      case 'GET /api/v1/masar/rewards':
        return send(200, { points: 0, free_shipments: 0, points_per_shipment: 0,
          free_shipment_threshold: 0, referral_bonus: 0 });
      case 'POST /api/v1/masar/logout':
        return send(200, { success: true });
      default:
        return send(404);
    }
  });
  server.listen(port, '127.0.0.1');
  await once(server, 'listening');
  return { calls, close: () => server.close() };
}

module.exports = { origin, credentials, start };
