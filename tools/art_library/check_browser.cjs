// Headless browser only; never opens an owner's browser/profile or foreground UI.
const {chromium}=require('playwright');
const fs=require('fs');const path=require('path');const {pathToFileURL}=require('url');
async function main(){
 const root=path.resolve(__dirname,'../..');const out=path.resolve(process.argv[2]||path.join(root,'build/local-art-library-v1'));
 fs.mkdirSync(out,{recursive:true});const errors=[];let checks=0;
 function check(ok,message){checks++;if(!ok)throw new Error(message)}
 const browser=await chromium.launch({headless:true,executablePath:process.env.DEPTHS_CHROME||'C:/Program Files/Google/Chrome/Application/chrome.exe',args:['--allow-file-access-from-files']});
 try{
 const context=await browser.newContext({viewport:{width:1280,height:900},acceptDownloads:true});const page=await context.newPage();page.on('pageerror',e=>errors.push(e.message));
 const url=pathToFileURL(path.join(root,'docs/art-library/index.html')).href;
 await page.goto(url);await page.waitForFunction(()=>document.querySelectorAll('.card').length>0);
 check(await page.locator('#views [aria-pressed="true"]').getAttribute('data-view')==='current','Current view is default');
 check(await page.locator('.card:not(.current_3d):not(.current_2d):not(.current_art)').count()===0,'Default excludes retained history');
 await page.screenshot({path:path.join(out,'desktop-current.png')});
 await page.getByRole('button',{name:'Conversion queue',exact:true}).click();
 check(await page.locator('.card').first().getAttribute('data-id')==='prop.goblin-stash','Curated work comes first');
 check(await page.locator('.card[data-id="prop.iron-seam"]').innerText().then(x=>x.includes('existing model')),'Existing iron model is a hookup task');
 check(await page.locator('.card').filter({hasText:'Retained sprite is required'}).count()===0,'Enemy fallbacks not missing conversions');
 await page.locator('#action').selectOption('repaint_then_model');check(await page.locator('.card').count()===2,'Confirmed source-prep work separated from review candidates');
 await page.locator('#action').selectOption('hookup_review');check(await page.locator('.card').count()===4,'Existing-model hookup filter');await page.locator('#action').selectOption('');
 await page.screenshot({path:path.join(out,'desktop-queue.png')});
 await page.locator('#search').fill('goblin stash');check(await page.locator('.card').count()===1,'Search selects one object');
 await page.locator('#region').selectOption('Goblin Fortress');check(await page.locator('.card').count()===1,'Region combines with search');
 await page.locator('#region').selectOption('Grove');check(await page.locator('#empty').isVisible(),'Empty result state works');
 await page.locator('#search').fill('');await page.locator('#region').selectOption('');
 await page.getByRole('button',{name:'Model / art ready',exact:true}).click();check(await page.locator('.card').count()===13,'Ready models and five pending pictures remain distinct from live bindings');
 await page.locator('#search').fill('Flower Knight');check(await page.locator('.card').count()===1,'Only masculine selected boss in ready view');
 await page.reload();check(await page.locator('#search').inputValue()==='Flower Knight','Search survives reload');check(await page.locator('#views [aria-pressed="true"]').getAttribute('data-view')==='ready','View survives reload');
 await page.getByRole('button',{name:'Archive & review',exact:true}).click();check(await page.locator('.card.archive').count()===1,'Superseded boss available in archive');
 await page.locator('#search').fill('');await page.getByRole('button',{name:'Concepts & sources',exact:true}).click();
 check(await page.locator('.card.source').count()>0,'Sources are browsable');
 await page.getByRole('button',{name:'All objects',exact:true}).click();
 const first=await page.locator('.card').first().getAttribute('data-id');await page.getByRole('button',{name:'Next',exact:true}).click();
 check(await page.locator('.card').first().getAttribute('data-id')!==first,'Pagination advances');await page.getByRole('button',{name:'Previous',exact:true}).click();
 check(await page.locator('.card').first().getAttribute('data-id')===first,'Pagination returns');
 await page.getByRole('button',{name:'Conversion queue',exact:true}).click();
 await page.locator('.card').first().locator('summary').click();check(await page.locator('.card').first().locator('details').getAttribute('open')!==null,'References open');
 const downloadPromise=page.waitForEvent('download');await page.locator('#queue-download').click();const download=await downloadPromise;
 const downloaded=path.join(out,'downloaded-queue.json');await download.saveAs(downloaded);const queue=JSON.parse(fs.readFileSync(downloaded,'utf8'));
 check(queue.length>0&&queue[0].id==='prop.goblin-stash','Queue download contains actual ordered work');
 for(const size of[{width:1280,height:900},{width:844,height:390},{width:390,height:844}]){
  await page.setViewportSize(size);await page.locator('#search').fill('goblin stash');
  await page.locator('.card').first().scrollIntoViewIfNeeded();await page.waitForFunction(()=>[...document.images].filter(i=>i.loading!=='lazy'||i.getBoundingClientRect().top<innerHeight).every(i=>i.complete));
  check(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'No horizontal overflow '+size.width);
  check(await page.locator('.card img').evaluateAll(images=>images.every(i=>i.complete&&i.naturalWidth>0)),'Visible preview loads '+size.width);
  await page.screenshot({path:path.join(out,'object-'+size.width+'.png')});
 }
 check(errors.length===0,'No browser script errors');
 fs.writeFileSync(path.join(out,'browser-validation.json'),JSON.stringify({checks,errors,headless:true,owner_browser_profile_used:false,screenshots:['desktop-current.png','desktop-queue.png','object-1280.png','object-844.png','object-390.png']},null,2)+'\n');
 console.log(JSON.stringify({checks,errors,output:out}));
 }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
