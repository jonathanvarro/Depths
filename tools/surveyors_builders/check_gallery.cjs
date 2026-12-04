const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-surveyors-builders-v1');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/surveyors-builders-v1/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===4,'Four paintings');
  check(await page.locator('img').evaluateAll(xs=>xs.every(i=>i.naturalWidth>=1024)),'Full-resolution masters load');
  check(await page.locator('main').count()===2,'Climb and builders distinct groups');
  await page.screenshot({path:path.join(out,'dark-1280.png'),fullPage:true});
  await page.locator('#backdrop').click();check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.screenshot({path:path.join(out,'light-1280.png'),fullPage:true});
  await page.locator('#backdrop').click();check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark toggle returns');
  await page.locator('summary').first().click();check(await page.locator('details').first().evaluate(d=>d.open),'Prompt/hash disclosure');
  await page.locator('summary').first().click();
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No horizontal overflow '+size.width);
   await page.screenshot({path:path.join(out,'gallery-'+size.width+'.png'),fullPage:true});
  }
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('SURVEYORS_BUILDERS_GALLERY',checks,'checks passed');
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
