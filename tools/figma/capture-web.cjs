// Run from apps/web after installing playwright and starting Next on port 3000.
const {chromium}=require(process.cwd()+'/node_modules/playwright');
const fs=require('node:fs');
(async()=>{
  const browser=await chromium.launch({headless:true});
  fs.mkdirSync('figma-screenshots',{recursive:true});
  for(const name of ['W01','W05','A03','A04']){
    const mobile=name.startsWith('A');
    const page=await browser.newPage({viewport:mobile?{width:393,height:852}:{width:1440,height:1024},deviceScaleFactor:1});
    await page.goto('http://127.0.0.1:3000/design-preview/'+name,{waitUntil:'networkidle'});
    await page.locator('svg[role="group"]').waitFor();
    await page.screenshot({path:'figma-screenshots/'+name+'-web.png'});
    await page.close();
  }
  await browser.close();
})().catch(e=>{console.error(e);process.exit(1)});
