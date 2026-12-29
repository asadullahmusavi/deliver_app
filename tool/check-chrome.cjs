// Run against a debug server using the demo account or --live for local API checks.
// Only the browser check needs playwright-core. The Flutter app does not.
const { chromium } = require('playwright-core');
const assert = require('node:assert/strict');
const en = require('../assets/translations/en.json');
const ar = require('../assets/translations/ar.json');

const mock = require('./mock-masar.cjs');
const lan = process.argv.includes('--lan');
const live = lan || process.argv.includes('--live');
const hosted = 'https://api.mshwaar.cloud';
const origin = lan ? process.env.LAN_ORIGIN : live ? 'http://127.0.0.1:8181' : 'http://127.0.0.1:8180';
const stages = ['step_created', 'step_picked_up', 'step_in_transit',
  'step_arrived_branch', 'current_status', 'step_delivered'];

async function check() {
  const browser = await chromium.launch({ channel: 'chrome', headless: true,
    // Keep remote maps offline without intercepting requests. Playwright's
    // page.route would answer CORS preflights before they reach the test API.
    args: ['--enable-unsafe-swiftshader',
      `--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1, EXCLUDE localhost, EXCLUDE ${new URL(origin).hostname}`] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  page.setDefaultTimeout(20000);
  const button = name => page.getByRole('button', { name, exact: true }).first();
  const click = async locator => {
    await locator.waitFor({state: 'visible'});
    await locator.click({ force: true });
  };

  async function loadApp() {
    if (page.url().startsWith(origin)) await page.reload();
    else await page.goto(origin);
    const semantics = page.locator('flt-semantics-placeholder');
    await semantics.waitFor({state: 'attached', timeout: 60000});
    await semantics.evaluate(element => element.click());
  }
  let api;
  try {
    if (live) api = await mock.start(origin);
    if (lan) {
      // Exercise the hosted app with synthetic data on an HTTP LAN origin.
      // Only the separate hosted probe may contact the real API.
      await page.route(hosted + '/**', async route => {
        const request = route.request();
        const url = new URL(request.url());
        const response = await route.fetch({
          url: mock.origin + url.pathname + url.search,
          maxRedirects: 0,
          headers: { ...request.headers(), origin },
        });
        await route.fulfill({ response });
      });
    }
    await loadApp();
    if (live) {
      const type = async (kind, value) => {
        const input = page.locator('input[data-semantics-role="text-field"][type="' + kind + '"]');
        await click(input);
        await page.locator('input[type="' + kind + '"]:focus').first().waitFor({ state: 'attached' });
        await page.keyboard.type(value, { delay: 40 });
      };
      await type('text', mock.credentials.email_or_username);
      await type('password', mock.credentials.password);
      // The protected inbox request proves Flutter read back the bearer token.
      const expectApi = async (path, action) => {
        const expected = new URL('/api/v1/masar/' + path, lan ? hosted : mock.origin);
        if (path === 'notifications') expected.searchParams.set('limit', '40');
        const [response] = await Promise.all([
          page.waitForResponse(response => response.url() === expected.href &&
            response.request().method() !== 'OPTIONS'),
          action(),
        ]);
        assert.equal(response.status(), 200, path + ' request failed');
      };
      await expectApi('notifications', () => click(button(en.login)));
      await button(en.nav_all_shipments).waitFor();
      if (lan) {
        assert.equal(await page.evaluate(() => window.isSecureContext), false);
        const persisted = await page.evaluate(() => JSON.stringify([localStorage, sessionStorage]));
        assert(!persisted.includes(mock.token));
        const seenSessions = () => api.calls.filter(call => call === 'GET /api/v1/masar/me').length;
        const beforeReload = seenSessions();
        await loadApp();
        await button(en.login).waitFor();
        assert.equal(seenSessions(), beforeReload);
        assert.deepEqual(errors, []);
        console.log('Verified HTTP LAN sign-in, authenticated inbox and session reset on reload.');
        return;
      }
      assert(api.calls.includes('OPTIONS /api/v1/masar/login'), 'Missing CORS preflight');
      const choosePlace = async (action, name) => {
        assert.equal(await button(en.review_confirm).count(), 0);
        await click(button(action));
        if (action === en.set_pickup) {
          await click(page.getByRole('textbox').first());
          await page.keyboard.type('Qurum', { delay: 30 });
        }
        const place = button(name).or(page.getByLabel(name, { exact: true }))
          .or(page.getByText(name, { exact: true })).first();
        await place.scrollIntoViewIfNeeded();
        await click(place);
      };
      await choosePlace(en.set_pickup, 'Al Qurum, Bawshar');
      assert(!api.calls.includes('POST /api/v1/masar/shipments/quotes'));
      await expectApi('shipments/quotes', () => choosePlace(en.set_destination, 'Nizwa'));
      const viewQuery = button(en.rate_query_view);
      await viewQuery.scrollIntoViewIfNeeded();
      assert(!api.calls.includes('GET /api/v1/masar/carriers'));
      await expectApi('carriers', () => click(viewQuery));
      const matching = /matching_rows\D*4/;
      const queryResult = page.getByText(matching).or(page.getByLabel(matching)).first();
      await queryResult.waitFor();
      await click(button(en.close));
      // The shipment tutorial also has a Close button after the dialog exits.
      await queryResult.waitFor({ state: 'hidden' });
      await viewQuery.waitFor();
      assert.equal(api.calls.filter(x => x === 'GET /api/v1/masar/carriers').length, 1);
      assert(!api.calls.includes('POST /api/v1/masar/checkout/quotes'));
      const refresh = page.getByRole('button', { name: en.refresh_rates, exact: true }).last();
      await expectApi('shipments/quotes', () => click(refresh));
      assert.equal(api.calls.filter(x => x === 'POST /api/v1/masar/shipments/quotes').length, 2);
      console.log('Verified empty rates, on-demand query details and a successful refresh.');
      const rate = page.getByRole('radio', { name: /Coast Express/ });
      await rate.scrollIntoViewIfNeeded();
      await click(rate);
      await page.getByRole('radio', { name: /Coast Express/, checked: true }).waitFor();
      await expectApi('checkout/quotes', () => click(button(en.review_confirm)));
      await button(en.checkout_submit).waitFor();
      assert(await button(en.checkout_submit).isEnabled(), 'Valid quote must allow recipient submission');
      assert.equal(await button(en.checkout_price).count(), 0);
      assert.equal(api.calls.filter(x => x === 'POST /api/v1/masar/checkout/quotes').length, 1);
      assert.equal(await page.getByText(/^API ·/).count(), 0);
      assert(!api.calls.includes('POST /api/v1/masar/shipments'));
      console.log('Verified Complete order is enabled without a booking flag. No booking was made.');
      await expectApi('notifications', loadApp);
      await button(en.nav_all_shipments).waitFor();
      assert.equal(api.calls.filter(call => call === 'POST /api/v1/masar/login').length, 1);
      await click(page.getByRole('img', {name: 'Treends'}).first());
      await expectApi('logout', () => click(page.getByRole('menuitem', {name: en.logout, exact: true})));
      await button(en.login).waitFor();
      await loadApp();
      await button(en.login).waitFor();
      assert.deepEqual(errors, []);
      console.log('Verified cross-origin sign-in, bearer session restoration and logout in Chrome.');
      return;
    }
    await click(button(en.login));
    await click(button(en.nav_all_shipments));
    console.log('Signed in to the demo and opened All shipments.');

    for (const lang of [en, ar]) {
      if (lang === ar) {
        await click(page.getByRole('button', {name: /عربي/}).first());
        await button(ar.track_btn).waitFor();
        await page.setViewportSize({width: 390, height: 844});
      }
      await click(page.getByRole('textbox').last());
      const editor = page.locator('input:focus, textarea:focus').first();
      await editor.waitFor({state: 'attached'});
      const trackingCode = 'MSR-2612-4688';
      // The existing controller survives a locale change. Web accessibility
      // focus may restore the old selection after a resize, so verify the value.
      if (lang === en) {
        await page.keyboard.type(trackingCode, { delay: 40 });
      } else if (await editor.inputValue() !== trackingCode) {
        await editor.fill(trackingCode);
      }
      assert.equal(await editor.inputValue(), trackingCode);
      await page.keyboard.press('Enter');
      const close = button(lang === en ? 'Close' : 'إغلاق');
      await close.waitFor();
      const snapshot = await page.locator('body').ariaSnapshot();
      let index = snapshot.indexOf(lang.shipment_history);
      assert(index >= 0, 'Missing tracking history');
      for (const key of stages) {
        index = snapshot.indexOf(lang[key], index + 1);
        assert(index >= 0, 'Missing or misplaced stage: ' + key);
      }
      console.log('Verified pickup timeline in ' + lang.nav_all_shipments);
      await click(close);
      await close.waitFor({state:'hidden'});
    }
    await click(button(ar.logout));
    await button(ar.login).waitFor();
    await loadApp();
    await button(ar.login).waitFor();
    assert.deepEqual(errors, []);
    console.log('Signed out and verified Arabic was restored after a full reload.');
  } catch (error) {
    if (api) console.error('Mock API requests', api.calls);
    console.error('Portal screen', (await page.locator('body').ariaSnapshot()).slice(0, 1600));
    console.error('Page errors', errors);
    throw error;
  } finally {
    api?.close();
    await browser.close();
  }
}

check().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
