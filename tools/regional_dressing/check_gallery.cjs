// Isolated headless browser; no owner browser/profile or visible windows.
const {chromium}=require('playwright');
const fs=require('fs');const path=require('path');const {pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..');
 const out=path.resolve(process.argv[2]||path.join(root,'build/local-regional-dressing-v1'));
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 function check(ok,message){checks++;if(!ok)throw new Error(message)}
 const browser=await chromium.launch({headless:true,channel:process.env.DEPTHS_BROWSER_CHANNEL||undefined});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/regional-dressing-v1/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===9,'Nine source cards');
  check(await page.locator('img').evaluateAll(xs=>xs.every(i=>i.complete&&i.naturalWidth>=1024)),'All original images load');
  for(const region of ['Fungal Hollows','Jail','Drowned Galleries / Black Reservoir']){
   await page.locator('#region').selectOption(region);
   check(await page.locator('article:visible').count()===3,'Three sources in '+region);
  }
  await page.locator('#region').selectOption('');
  await page.locator('#backdrop').click();check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.locator('#backdrop').click();check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark alpha preview');
  await page.locator('article').first().locator('summary').click();
  check(await page.locator('article').first().locator('details').evaluate(d=>d.open),'Exact prompt opens');
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);
   check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No horizontal overflow '+size.width);
   await page.screenshot({path:path.join(out,'gallery-'+size.width+'.png'),fullPage:true});
  }
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('REGIONAL_GALLERY',checks,'checks passed;',out);
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
