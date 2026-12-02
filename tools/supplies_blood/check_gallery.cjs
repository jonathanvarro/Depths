const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-supplies-blood-v1/browser');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/supplies-blood-v1/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('.icons').count()===3,'Three supply sets');
  check(await page.locator('.icons img').count()===9,'128/64/32 display examples');
  check(await page.locator('.material').count()===6,'Two repeats, three phone views and lit corner');
  check(await page.locator('.repeat').evaluateAll(async xs=>(await Promise.all(xs.map(x=>new Promise(resolve=>{const im=new Image();im.onload=()=>resolve(im.naturalWidth===512);im.onerror=()=>resolve(false);im.src=getComputedStyle(x).backgroundImage.slice(5,-2)})))).every(Boolean)),'Both raw repeating textures load');
  await page.screenshot({path:path.join(out,'dark-1280.png'),fullPage:true});
  await page.locator('#backdrop').click();check(await page.locator('body').evaluate(b=>b.classList.contains('paper')),'Parchment background');
  await page.screenshot({path:path.join(out,'paper-1280.png'),fullPage:true});
  await page.locator('summary').first().click();check(await page.locator('details').first().evaluate(d=>d.open),'Master/prompt disclosure');
  await page.locator('summary').first().click();
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No overflow '+size.width);
  }
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('SUPPLIES_BLOOD_GALLERY',checks,'checks passed');
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
