const assert=require('node:assert/strict');
const http=require('node:http');
const {spawn}=require('node:child_process');
const {once}=require('node:events');
const delay=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
  const requests=[];
  const rooms=Array.from({length:25},(_,i)=>({id:i+1,code:'B'+String(i+1).padStart(3,'0'),row:'B',
    occupancy:i===1?'EMPTY':'OCCUPIED',availability:i===1?'READY':'REPAIR',version:1}));
  const api=http.createServer((req,res)=>{
    const url=new URL(req.url,'http://localhost');requests.push(url);
    res.setHeader('Content-Type','application/json');
    if(url.pathname==='/api/v1/rows') return res.end(JSON.stringify([
      {code:'B',name:'Dãy B',room_count:25,occupancy_counts:{OCCUPIED:24,EMPTY:1,RESERVED:0},available_count:1}
    ]));
    if(url.pathname==='/api/v1/rooms') {
      const q=url.searchParams;
      const matches=rooms.filter(r=>r.row===q.get('row') && (!q.get('q') || r.code.includes(q.get('q').toUpperCase())) &&
        (!q.get('occupancy') || r.occupancy===q.get('occupancy')) && (!q.get('availability') || r.availability===q.get('availability')));
      return res.end(JSON.stringify({items:matches,total:matches.length}));
    }
    res.statusCode=404;res.end('{}');
  });
  api.listen(0,'127.0.0.1');await once(api,'listening');
  const next=spawn(process.execPath,['node_modules/next/dist/bin/next','start','--hostname','127.0.0.1','--port','3101'],{
    env:{...process.env,API_URL:'http://127.0.0.1:'+api.address().port+'/api/v1'},stdio:'inherit'});
  try {
    let ready=false;
    for(let i=0;i<60;i++){try{await fetch('http://127.0.0.1:3101/rows/B');ready=true;break;}catch{await delay(500);}}
    assert.ok(ready);
    const filtered=await (await fetch('http://127.0.0.1:3101/rows/B?q=B002&occupancy=EMPTY&availability=READY')).text();
    assert.match(filtered,/B002, Trống/);
    assert.ok(requests.some(u=>u.pathname.endsWith('/rooms') && u.searchParams.get('row')==='B' &&
      u.searchParams.get('q')==='B002' && u.searchParams.get('occupancy')==='EMPTY' && u.searchParams.get('availability')==='READY'));
    const second=await (await fetch('http://127.0.0.1:3101/rows/B?page=2&selected=B021')).text();
    assert.match(second,/B021, Đang sửa/);
    assert.match(second,/Trang trước/);
    const empty=await (await fetch('http://127.0.0.1:3101/rows/B?q=ZZZ')).text();
    assert.match(empty,/Không tìm thấy phòng phù hợp/);
    assert.equal((await fetch('http://127.0.0.1:3101/rows/Z')).status,404);
  } finally {next.kill();api.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
