// Integration check for the rendered inventory headline and API failure states.
const assert = require('node:assert/strict');
const http = require('node:http');
const {spawn} = require('node:child_process');
const {once} = require('node:events');
const delay = ms => new Promise(resolve => setTimeout(resolve, ms));

(async () => {
  let mode = 'data';
  const api = http.createServer((req, res) => {
    assert.equal(req.url, '/api/v1/rows');
    res.writeHead(mode === 'error' ? 503 : 200, {'Content-Type':'application/json'});
    res.end(JSON.stringify(mode === 'empty' ? [] : [
      {code:'A', name:'Dãy A', room_count:3, occupancy_counts:{OCCUPIED:2,EMPTY:1,RESERVED:0}, available_count:1},
      {code:'B', name:'Dãy B', room_count:1, occupancy_counts:{OCCUPIED:1,EMPTY:0,RESERVED:0}, available_count:0},
    ]));
  });
  api.listen(0, '127.0.0.1');
  await once(api, 'listening');
  const port = api.address().port;
  const next = spawn(process.execPath, ['node_modules/next/dist/bin/next','start','--hostname','127.0.0.1','--port','3100'], {
    env:{...process.env, API_URL:'http://127.0.0.1:'+port+'/api/v1'}, stdio:'inherit',
  });
  try {
    let response;
    for (let i=0; i<60; i++) {
      try { response = await fetch('http://127.0.0.1:3100'); break; }
      catch { await delay(500); }
    }
    assert.ok(response, 'Next server did not start');
    assert.match(await response.text(), /2 dãy, 3 phòng có người, 1 phòng trống/);
    mode = 'empty';
    assert.match(await (await fetch('http://127.0.0.1:3100')).text(), /Chưa có dãy phòng/);
    mode = 'error';
    assert.match(await (await fetch('http://127.0.0.1:3100')).text(), /Chưa kết nối được dữ liệu dãy phòng/);
  } finally {
    next.kill();
    api.close();
  }
})().catch(error => { console.error(error); process.exitCode=1; });
