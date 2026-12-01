// Isolated headless browser; never uses the owner's profile or visible screen.
const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),{pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..'),out=path.join(root,'build/local-execution-art-v2');
 fs.mkdirSync(out,{recursive:true});let checks=0;const errors=[];
 const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
 const browser=await chromium.launch({headless:true,channel:process.env.DEPTHS_BROWSER_CHANNEL||'msedge'});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(root,'art/concepts/jail-execution-sharp-v2/inspector.html')).href);
  await page.waitForFunction(()=>[...document.images].every(i=>i.complete&&i.naturalWidth>0));
  check(await page.locator('article').count()===16,'16 cards');
  check(await page.locator('img').evaluateAll(xs=>xs.length===22&&xs.every(i=>i.complete&&i.naturalWidth>=1024)),'16 masters + 6 retained plates loaded');
  for(const [cat,n] of [['character',6],['prop',5],['surface',2],['decal',3]]){
   await page.locator('#category').selectOption(cat);
   check(await page.locator('article:visible').count()===n,'Filter '+cat);
  }
  await page.locator('#category').selectOption('character');
  await page.locator('details.before').first().locator('summary').click();
  check(await page.locator('details.before').first().evaluate(d=>d.open),'Before comparison opens');
  await page.locator('details.before').first().locator('summary').click();
  await page.locator('#backdrop').click();
  check(await page.locator('body').evaluate(b=>b.classList.contains('light')),'Light alpha preview');
  await page.screenshot({path:path.join(out,'characters-light.png'),fullPage:true});
  await page.locator('#backdrop').click();
  check(!await page.locator('body').evaluate(b=>b.classList.contains('light')),'Dark alpha preview');
  for(const cat of ['character','prop','surface','decal']){
   await page.locator('#category').selectOption(cat);
   if(cat==='surface')await page.locator('article:visible details').first().locator('summary').click();
   await page.screenshot({path:path.join(out,cat+'-desktop.png'),fullPage:true});
  }
  check(await page.locator('.repeat').count()===2,'Two repeat previews');
  await page.locator('#category').selectOption('');
  await page.locator('article').first().locator('details').last().locator('summary').click();
  check(await page.locator('article').first().locator('details').last().evaluate(d=>d.open),'Prompt/hash disclosure');
  for(const size of [{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
   await page.setViewportSize(size);
   check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No overflow '+size.width);
  }
  await page.locator('#category').selectOption('character');
  await page.screenshot({path:path.join(out,'characters-phone.png'),fullPage:true});
  check(errors.length===0,'No browser errors');
  fs.writeFileSync(path.join(out,'validation.json'),JSON.stringify({checks,errors,headless:true,owner_profile_used:false},null,2)+'\n');
  console.log('EXECUTION_GALLERY',checks,'checks passed;',out);
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
