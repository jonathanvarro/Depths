const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-city-ruined-v2');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/city-ruined-v2/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===6,'Six ruined variants');
  check(await page.locator('img').evaluateAll(xs=>xs.length===12&&xs.every(i=>i.naturalWidth>=1024)),'Six new + six cleaner originals load');
  check(await page.locator('figure.original:visible').count()===0,'Originals hidden by default');
  await page.locator('#compare').click();
  check(await page.locator('figure.original:visible').count()===6,'All cleaner comparisons open');
  await page.locator('#compare').click();
  check(await page.locator('figure.original:visible').count()===0,'Comparison toggle closes');
  await page.locator('#backdrop').click();check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.screenshot({path:path.join(out,'ruined-light.png'),fullPage:true});
  await page.locator('#compare').click();
  await page.screenshot({path:path.join(out,'comparison-light.png'),fullPage:true});
  await page.locator('#compare').click();
  await page.locator('#backdrop').click();check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark alpha preview');
  await page.locator('summary').first().click();
  check(await page.locator('details').first().evaluate(d=>d.open),'Prompt opens');
  await page.locator('summary').first().click();
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);
   check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No overflow '+size.width);
   await page.screenshot({path:path.join(out,'gallery-'+size.width+'.png'),fullPage:true});
  }
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('CITY_RUINED_GALLERY',checks,'checks passed;',out);
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
