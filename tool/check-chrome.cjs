// Run against a debug server using the local demo account and sample parcels.
// Only the browser check needs playwright-core. The Flutter app does not.
const { chromium } = require('playwright-core');
const assert = require('node:assert/strict');
const en = require('../assets/translations/en.json');
const ar = require('../assets/translations/ar.json');

const origin = 'http://127.0.0.1:8180';
const stages = ['step_created', 'step_picked_up', 'step_in_transit',
  'step_arrived_branch', 'current_status', 'step_delivered'];

async function check() {
  const browser = await chromium.launch({ channel: 'chrome', headless: true,
    args: ['--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  page.setDefaultTimeout(20000);
  const button = name => page.getByRole('button', { name, exact: true }).first();
  const click = async locator => {
    await locator.waitFor({state: 'visible'});
    await locator.click({ force: true });
  };

  try {
    // Keep the smoke test independent of remote maps and chat providers.
    await page.route('**/*', route => {
      const url = new URL(route.request().url());
      return url.origin === origin || ['data:', 'blob:'].includes(url.protocol)
        ? route.continue() : route.abort();
    });
    await page.goto(origin);
    const semantics = page.locator('flt-semantics-placeholder');
    await semantics.waitFor({state: 'attached', timeout: 60000});
    await semantics.evaluate(element => element.click());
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
      await page.locator('input:focus, textarea:focus').first().waitFor({state: 'attached'});
      await page.keyboard.press('Control+a');
      await page.keyboard.type('MSR-2612-4688', { delay: 40 });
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
    assert.deepEqual(errors, []);
    console.log('Signed out successfully.');
  } catch (error) {
    console.error('Demo screen', (await page.locator('body').ariaSnapshot()).slice(0, 1600));
    console.error('Page errors', errors);
    throw error;
  } finally {
    await browser.close();
  }
}

check().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
