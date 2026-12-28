// Chrome smoke test only. Bind to loopback and accept one synthetic login.
const { createServer } = require('node:http');
const { once } = require('node:events');

const port = 8000;
const origin = `http://127.0.0.1:${port}`;
const credentials = { email_or_username: 'chrome-test', password: 'BrowserTest42' };
const token = '1|local-smoke-session';

async function start(clientOrigin) {
  const calls = [];
  let quoteAttempts = 0;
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

    if (method === 'GET' && pathname === '/api/v1/masar/capabilities') {
      return send(200, { registration: true, recovery: false });
    }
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
        return send(200, { items: [], unread: 0 });
      case 'GET /api/v1/masar/announcements':
        return send(200, { items: [] });
      case 'GET /api/v1/masar/branches':
        return send(200, { branches: [] });
      case 'GET /api/v1/masar/carriers':
        return send(200, { carriers: [
          { id: 1, name: 'Oasis Express', services: ['standard', 'vip'],
            home_delivery: false, branch_pickup: true, cod: false },
          { id: 2, name: 'Coast Express', services: ['standard'],
            home_delivery: false, branch_pickup: true, cod: false },
        ] });
      case 'GET /api/v1/masar/me':
        return send(200, { id: 7, name: 'Chrome Customer', phone: '+96891234567', cod_enabled: false });
      case 'GET /api/v1/masar/ratings':
        return send(200, { id: 0, score: null });
      case 'GET /api/v1/masar/merchant-applications':
        return send(200, { status: null });
      case 'GET /api/v1/masar/booking-requests/recover':
        return send(200, { found: false });
      case 'GET /api/v1/masar/rewards':
        return send(200, { points: 0, free_shipments: 0, points_per_shipment: 0,
          free_shipment_threshold: 0, referral_bonus: 0 });
      case 'POST /api/v1/masar/shipments/quotes': {
        let raw = '';
        for await (const chunk of request) raw += chunk;
        const quote = JSON.parse(raw);
        if (quote.rate_check !== true || quote.sort !== 'cheapest' ||
            quote.from !== '23.61300, 58.48400' || quote.to !== '22.93300, 57.53300' ||
            quote.branch !== null || quote.branch_pickup !== false || quote.orders !== 1) {
          return send(422);
        }
        // Duplicate prices exclude both services until the manual refresh.
        if (++quoteAttempts === 1) {
          return send(200, { quotes: [],
            rate_check: { matching_rows: 4, duplicate_groups: 2, other_options: 3 } });
        }
        return send(200, { rate_check: { matching_rows: 2, duplicate_groups: 0, other_options: 3 }, quotes: [
          { carrier: 'Oasis Express', carrier_id: 1, service: 'standard',
            price_omr: '2.300', pickup_fee_omr: '0.500', eta_hours: 36 },
          { carrier: 'Coast Express', carrier_id: 2, service: 'standard',
            price_omr: '2.600', pickup_fee_omr: '0.500', eta_hours: 24 },
        ] });
      }
      case 'POST /api/v1/masar/checkout/quotes': {
        let raw = '';
        for await (const chunk of request) raw += chunk;
        const order = JSON.parse(raw).orders?.[0];
        if (order?.carrier_id !== 2 || order.service !== 'standard') return send(422);
        return send(200, { booking_enabled: true, currency: 'OMR',
          quote_id: '88888888-4444-4444-8888-aaaaaaaaaaaa', expires_in: 600,
          total_omr: '2.600', pickup_fee_omr: '0.500', donation_omr: '0.000',
          lines: [{ client_order_id: 'parcel-0', shipping_omr: '2.100',
            service: 'standard', eta_hours: 24 }] });
      }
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

module.exports = { origin, credentials, token, start };
