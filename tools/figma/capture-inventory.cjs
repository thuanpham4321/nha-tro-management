// Render the inventory screen against synthetic API responses for CI review.
const http=require('node:http');
const assert=require('node:assert/strict');
const {once}=require('node:events');
const fs=require('node:fs');
const {chromium}=require(process.cwd()+'/node_modules/playwright');
(async()=>{
  const rooms=Array.from({length:100},(_,i)=>({id:i+1,code:'A'+String(i+1).padStart(3,'0'),row:'A',version:1,
    occupancy:i%7===0?'EMPTY':i%9===0?'RESERVED':'OCCUPIED',
    availability:i%13===0?'REPAIR':i%23===0?'INACTIVE':'READY'}));
  const count=state=>rooms.filter(r=>r.occupancy===state).length;
  const api=http.createServer((req,res)=>{
    const url=new URL(req.url,'http://localhost'),q=url.searchParams;
    res.setHeader('Content-Type','application/json');
    if(url.pathname==='/api/v1/rows') return res.end(JSON.stringify([{code:'A',name:'Dãy A',room_count:rooms.length,
      occupancy_counts:{EMPTY:count('EMPTY'),RESERVED:count('RESERVED'),OCCUPIED:count('OCCUPIED')},
      available_count:rooms.filter(r=>r.occupancy==='EMPTY'&&r.availability==='READY').length}]));
    if(url.pathname==='/api/v1/rooms') {
      const result=rooms.filter(r=>r.row===q.get('row')&&(!q.get('q')||r.code.includes(q.get('q').toUpperCase()))&&
        (!q.get('occupancy')||r.occupancy===q.get('occupancy'))&&(!q.get('availability')||r.availability===q.get('availability')));
      const size=Number(q.get('page_size')),start=(Number(q.get('page'))-1)*size;
      return res.end(JSON.stringify({items:result.slice(start,start+size),total:result.length}));
    }
    res.statusCode=404;res.end('{}');
  });
  api.listen(18080,'127.0.0.1');await once(api,'listening');
  let browser;
  try {
    browser=await chromium.launch({headless:true});
    const page=await browser.newPage({viewport:{width:1440,height:1024}});
    await page.goto('http://127.0.0.1:3000/rows/A',{waitUntil:'networkidle'});
    await page.getByText('Lọc phòng',{exact:true}).waitFor();
    fs.mkdirSync('figma-screenshots',{recursive:true});
    await page.screenshot({path:'figma-screenshots/W05-inventory.png',fullPage:true});
    await page.getByRole('link',{name:'Chọn A003',exact:true}).click();
    await page.waitForURL(url=>url.searchParams.get('selected')==='A003');
    await page.getByRole('link',{name:'Trang sau',exact:true}).click();
    await page.waitForURL(url=>url.searchParams.get('page')==='2');
    await page.getByLabel('Tìm mã phòng').fill('A002');
    await page.getByLabel('Trạng thái thuê').selectOption('OCCUPIED');
    await page.getByLabel('Khả dụng').selectOption('READY');
    await page.getByRole('button',{name:'Lọc phòng'}).click();
    await page.waitForURL(url=>url.searchParams.get('q')==='A002');
    await page.getByRole('link',{name:/^A002,/}).waitFor();
    assert.equal(new URL(page.url()).searchParams.get('occupancy'),'OCCUPIED');
    await page.getByLabel('Tìm mã phòng').fill('ZZZ');
    await page.getByRole('button',{name:'Lọc phòng'}).click();
    await page.getByText('Không tìm thấy phòng phù hợp.').waitFor();
    await page.getByRole('link',{name:'Xóa bộ lọc'}).first().click();
    await page.getByRole('link',{name:'Trang sau',exact:true}).waitFor();
    await page.close();
  } finally {if(browser) await browser.close();api.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
