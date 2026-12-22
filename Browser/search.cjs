'use strict';
const {chromium} = require('playwright-core');
const ip = require('ipaddr.js');
const dns = require('node:dns').promises;
const https = require('node:https');
const fs = require('node:fs');
const query = fs.readFileSync(0,'utf8').trim();
let browser;
const compact = s => s.replace(/\s+/g,' ').trim();
async function search(context, source, url) {
  const page = await context.newPage();
  try {
    const res = await page.goto(url,{timeout:6500,waitUntil:'domcontentloaded'});
    if(!res?.ok()) return [];
    return await page.evaluate(kind => {
      const items = [];
      if(kind==='wiki'){
        for(const n of document.querySelectorAll('.mw-search-result')){
          const a=n.querySelector('.mw-search-result-heading a');
          if(a)items.push({title:a.textContent,link:a.href,body:n.querySelector('.searchresult')?.textContent||''});
        }
        if(!items.length && location.pathname.startsWith('/wiki/'))
          items.push({title:document.title,link:location.href,body:document.querySelector('main p:not(.mw-empty-elt)')?.innerText||''});
        return items.slice(0,3);
      }
      for(const n of document.querySelectorAll('item')){

        let link = n.querySelector('link')?.textContent;
        if(!link) continue;
        try {
          const u = new URL(link);

          if(!link || !/^https?:\/\//.test(link)) continue;
        } catch { continue; }
        const title = n.querySelector('title')?.textContent || '';
        const body = (n.querySelector('description'))?.textContent || '';
        if(title) items.push({title,link,body:body.replace(/<[^>]*>/g,' ')});
      }
      return items.slice(0,8);
    },source);
  } finally { await page.close(); }
}

// Read a public HTTPS document without cookies. Pin the resolved address and reject redirects.
async function read(context, link) {
  const u = new URL(link);
  if(u.protocol!=='https:' || u.port || u.username || u.password || !u.hostname.includes('.') ||
     /(?:^|\.)(?:localhost|local|internal|lan|home|arpa)$/.test(u.hostname)) throw Error('public HTTPS required');
  const {address,family} = await dns.lookup(u.hostname,{family:4});
  if(ip.parse(address).range()!=='unicast') throw Error('private address');
  const page=await context.newPage();
  try {
    const html=await new Promise((resolve,reject)=>{
      const request=https.get(u,{agent:false,family,lookup:(_h,_o,cb)=>cb(null,address,family),
        signal:AbortSignal.timeout(5500),headers:{Accept:'text/html'}},res=>{
        if(res.statusCode!==200 || !/^text\/html/i.test(res.headers['content-type']||'')){
          res.destroy();reject(Error('not HTML'));return;
        }
        const chunks=[];let size=0;
        res.on('data',chunk=>{size+=chunk.length;if(size>2000000)res.destroy(Error('too large'));else chunks.push(chunk)});
        res.on('end',()=>{
          try {
            let data=Buffer.concat(chunks);
            const z=require('node:zlib'),opts={maxOutputLength:4000000};
            if(data[0]===31 && data[1]===139) data=z.gunzipSync(data,opts);
            else if(res.headers['content-encoding']==='br') data=z.brotliDecompressSync(data,opts);
            resolve(data.toString('utf8'));
          }catch(err){reject(err)}
        });res.on('error',reject);
      });request.on('error',reject);
    });
    await page.route('**/*',r=>r.abort());
    await page.setContent(html,{waitUntil:'domcontentloaded',timeout:2500});
    const text=await page.evaluate(()=>{
      document.querySelectorAll('script,style,nav,footer,header,aside,noscript,form,iframe').forEach(e=>e.remove());
      return (document.querySelector('article,main')||document.body).innerText;
    });
    return compact(text);
  } finally { await page.close(); }
}
async function main(){
  if(!query || query.length>1600) return 'Use a short search query or a public HTTPS link.';
  browser=await chromium.launch({executablePath:require("node:path").join(__dirname,"Chromium","chrome-headless-shell"),headless:true,chromiumSandbox:true,timeout:5000,args:['--mute-audio','--disable-notifications']});
  const ctx=await browser.newContext({acceptDownloads:false,javaScriptEnabled:false,serviceWorkers:'block'});
  await ctx.route('**/*',r=>r.request().resourceType()==='document' ? r.continue() : r.abort());
  if(/^https?:\/\//i.test(query)) return query+'\n'+(await read(ctx,query)).slice(0,4800);
  const q=encodeURIComponent(query).replaceAll('%20','+');
  const news=/\b(news|headlines|breaking|today|latest)\b|新闻|最新|今日/i.test(query);
  const sources = [
    ['wiki','https://en.wikipedia.org/w/index.php?search='+q],
    ['bing','https://www.bing.com/search?format=rss&q='+q],
  ];
  if(news) sources.unshift(['news','https://news.google.com/rss/search?q='+q]);
  const batches = await Promise.all(sources.map(([name,url])=>search(ctx,name,url).catch(()=>[])));
  const terms=query.toLowerCase().match(/[\p{L}\p{N}]{3,}/gu)||[];
  const seen=new Set();
  const results=batches.flat().filter(r=>{
    if(seen.has(r.link) || r.link.length>1200) return false;
    seen.add(r.link);
    const text=(r.title+' '+r.body).toLowerCase();
    return !terms.length || terms.filter(t=>text.includes(t)).length >= Math.min(2,terms.length) || (/[\u3400-\u9fff]/.test(query) && /[\u3400-\u9fff]/.test(text));
  }).slice(0,5);
  if(!results.length && !news) {
    const articles=await search(ctx,'news','https://news.google.com/rss/search?q='+q).catch(()=>[]);
    results.push(...articles.slice(0,4));
  }
  if(!results.length) return 'No usable search results. Search may be blocked. Do not guess.';
  return results.map(r=>'- '+compact(r.title).slice(0,180)+' ('+r.link+'): '+compact(r.body).slice(0,400)).join('\n');
}
const timer=setTimeout(()=>process.exit(1),19000);
process.on('SIGTERM',async()=>{await browser?.close();process.exit(1)});
main().then(text=>console.log(text)).catch(()=>console.log('Could not read that public page or search. Do not guess.'))
.finally(async()=>{await browser?.close();clearTimeout(timer)});
