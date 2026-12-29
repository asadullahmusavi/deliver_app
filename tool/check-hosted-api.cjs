// Read-only web compatibility check. Never supply account credentials here.
const base = 'https://api.mshwaar.cloud/api/v1/masar';
const origin = process.env.MASAR_WEB_ORIGIN || 'http://192.168.1.10:8080';

async function check(path, method) {
  const headers = { Origin: origin, Accept: 'application/json' };
  if (method === 'OPTIONS') {
    headers['Access-Control-Request-Method'] = 'POST';
    headers['Access-Control-Request-Headers'] = 'content-type,authorization';
  }
  const response = await fetch(base + path, {
    headers, method, redirect: 'manual', signal: AbortSignal.timeout(12000),
  });
  const allowed = response.headers.get('access-control-allow-origin');
  const cors = allowed === '*' || allowed === origin;
  console.log(method, path, response.status, 'web origin allowed', cors);
  if (!response.ok || !cors) throw Error('Unexpected response for ' + path);
  if (method === 'OPTIONS') {
    const list = key => (response.headers.get('access-control-allow-' + key) || '')
      .toLowerCase().split(',').map(item => item.trim());
    const methods = list('methods');
    const names = list('headers');
    if (!(methods.includes('post') || methods.includes('*')) ||
        !names.includes('authorization') ||
        !(names.includes('content-type') || names.includes('*'))) {
      throw Error('Check CORS methods and headers for ' + path);
    }
  } else {
    const options = await response.json();
    if (typeof options.registration !== 'boolean') {
      throw Error('Expected the Masar capabilities response');
    }
    console.log('Registration', options.registration, 'SMS', options.sms === true,
      'Recovery', options.recovery === true);
    if (options.cash_booking === 'pending_review') {
      console.log('Hosted API reports cash checkout for staff review. No order submitted.');
    } else {
      const warning = 'Hosted checkout update unconfirmed. Check the active backend release on api.mshwaar.cloud.';
      if (process.argv.includes('--require-checkout')) throw Error(warning);
      console.warn(warning);
    }
  }
}

Promise.allSettled([check('/capabilities', 'GET'), check('/login', 'OPTIONS')])
  .then(results => {
    for (const result of results) {
      if (result.status === 'rejected') {
        console.error(result.reason?.cause?.code || result.reason?.message);
        process.exitCode = 1;
      }
    }
  });
