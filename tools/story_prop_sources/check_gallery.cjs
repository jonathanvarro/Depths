const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-story-prop-sources-v1');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/story-props-3d-v1/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===2,'Two sources');
  check(await page.locator('img.source').evaluateAll(xs=>xs.length===2&&xs.every(i=>i.naturalWidth>=1024)),'Original masters load');
  check(await page.locator('img.portrait').evaluate(i=>i.naturalWidth===192),'Approved portrait loads');
  await page.locator('#backdrop').click();
  check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.screenshot({path:path.join(out,'sources-light.png'),fullPage:true});
  await page.locator('#backdrop').click();
  check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark alpha preview');
  await page.locator('article').first().locator('summary').click();
  check(await page.locator('article').first().locator('details').evaluate(d=>d.open),'Prompt opens');
  await page.locator('article').first().locator('summary').click();
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);
   check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No overflow '+size.width);
   await page.screenshot({path:path.join(out,'gallery-'+size.width+'.png'),fullPage:true});
  }
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('STORY_SOURCE_GALLERY',checks,'checks passed;',out);
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
