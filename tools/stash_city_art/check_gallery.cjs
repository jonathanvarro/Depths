// Isolated headless Edge; no visible browser or owner profile.
const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-stash-city-v1');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/stash-city-v1/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===8,'Eight source cards');
  check(await page.locator('img').evaluateAll(xs=>xs.length===8&&xs.every(i=>i.naturalWidth>=1024)),'All original PNGs load');
  for(const [cat,n] of [['stash',2],['city',6]]){
   await page.locator('#category').selectOption(cat);
   check(await page.locator('article:visible').count()===n,'Category '+cat);
  }
  await page.locator('#backdrop').click();check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.screenshot({path:path.join(out,'city-light.png'),fullPage:true});
  await page.locator('#category').selectOption('stash');
  await page.screenshot({path:path.join(out,'stash-light.png'),fullPage:true});
  await page.locator('#backdrop').click();check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark alpha preview');
  await page.locator('article:visible').first().locator('summary').click();
  check(await page.locator('article:visible').first().locator('details').evaluate(d=>d.open),'Prompt opens');
  await page.locator('article:visible').first().locator('summary').click();
  await page.locator('#category').selectOption('');
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);
   check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No overflow '+size.width);
   await page.screenshot({path:path.join(out,'gallery-'+size.width+'.png'),fullPage:true});
  }
  check(await page.locator('header').innerText().then(s=>s.includes('waiting for a specific City item list')),'Equipment wait is explicit');
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('STASH_CITY_GALLERY',checks,'checks passed;',out);
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
