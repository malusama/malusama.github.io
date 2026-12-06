const $ = selector => document.querySelector(selector);
const all = selector => [...document.querySelectorAll(selector)];
for (const a of all('.nav-links a')) if (a.pathname === location.pathname) a.setAttribute('aria-current', 'page');

// No HTML interpretation of search index strings, even if an entry contains markup.
export function safePostPath(value) {
  try {
    const url = new URL(value, location.origin);
    if (![location.origin, 'https://malu.moe'].includes(url.origin) || !url.pathname.startsWith('/post/')) return null;
    return url.pathname;
  } catch { return null; }
}
const personPath = '/tools/early-ccp-relationship-map/#person=';

function resultCard(path, title, summary, label, date) {
  const wrapper = document.createElement('div'); wrapper.className = 'post';
  const a = document.createElement('a'); a.className = 'post-link'; a.href = path;
  const copy = document.createElement('div'); copy.className = 'post-copy';
  const detail = document.createElement('div'); detail.className = 'post-detail';
  const meta = document.createElement(date ? 'time' : 'span');
  if (date) meta.dateTime = date;
  meta.textContent = label;
  const heading = document.createElement('h3'); heading.textContent = title;
  const description = document.createElement('p'); description.className = 'post-summary'; description.textContent = summary;
  detail.append(meta); copy.append(detail, heading, description); a.append(copy); wrapper.append(a);
  return wrapper;
}
function search() {
  const input = $('#search-query'); if (!input) return;
  const results = $('#search-results'), list = $('#articles-list'), status = $('#search-status');
  const filters = all('.filter-item'), clear = $('.clear-search');
  const people = JSON.parse(results.dataset.people || '[]');
  const selected = new Set(); let fuse, entries, loading = false;
  function render() {
    const query = input.value.trim().slice(0, 200);
    const active = query.length > 0 || selected.size > 0;
    clear.hidden = !active;
    if (!active) { results.hidden = true; list.hidden = false; status.textContent = ''; return; }
    if (!fuse) { status.textContent = loading ? '正在加载搜索…' : '搜索暂时不可用，可以继续浏览下方归档。'; return; }
    const matches = (query ? fuse.search(query).map(r => r.item) : entries)
      .filter(p => !selected.size || [...selected].some(c => p.categories.includes(c)));
    const needle = query.toLowerCase();
    const nodes = needle && !selected.size ? people.filter(([id, name, , aliases]) =>
      [name, ...aliases, id].some(term => term.toLowerCase().includes(needle))) : [];
    nodes.sort((a, b) => Number(b[1] === needle) - Number(a[1] === needle));
    list.hidden = true; results.hidden = false; results.replaceChildren();
    for (const [id, name, role] of nodes) {
      results.append(resultCard(personPath + encodeURIComponent(id), name, role, '人物关系图'));
    }
    for (const p of matches) {
      results.append(resultCard(safePostPath(p.permalink), p.title, p.summary, p.date.replaceAll('-', '.'), p.date));
    }
    const counts = [matches.length && `${matches.length} 篇文章`, nodes.length && `${nodes.length} 位人物`].filter(Boolean);
    status.textContent = counts.length ? `找到 ${counts.join('、')}` : '没有匹配的结果，试试其他关键词或清除筛选。';
  }
  async function init() {
    if (fuse || loading) return;
    loading = true; render();
    try {
      const [module, response] = await Promise.all([import('./vendor/fuse.mjs'), fetch('/index.json')]);
      if (!response.ok) throw new Error(`Index HTTP ${response.status}`);
      entries = (await response.json()).filter(p => safePostPath(p.permalink));
      fuse = new module.default(entries, {threshold:.3,ignoreLocation:true,keys:[{name:'title',weight:3},'contents','tags','categories']});
    } catch { fuse = undefined; }
    finally { loading = false; render(); }
  }
  function refresh() {
    if (fuse || loading) render();
    else init();
  }
  input.addEventListener('input', event => { if (!event.isComposing) refresh(); });
  input.addEventListener('compositionend', refresh);
  input.addEventListener('focus', init);
  for (const button of filters) button.addEventListener('click', () => {
    const value = button.dataset.value;
    selected.has(value) ? selected.delete(value) : selected.add(value);
    button.setAttribute('aria-pressed', String(selected.has(value)));
    refresh();
  });
  clear.addEventListener('click', () => { selected.clear(); input.value = ''; filters.forEach(b=>b.setAttribute('aria-pressed','false')); render(); input.focus(); });
}
search();

const toc = $('.toc details');
if (toc) {
  const media = matchMedia('(min-width: 1180px)');
  const resize = () => { toc.open = media.matches; };
  resize(); media.addEventListener('change', resize);
  const links = all('.toc a');
  const headings = links.map(a => document.getElementById(decodeURIComponent(a.hash.slice(1)))).filter(Boolean);
  let queued = false;
  function mark() {
    queued = false;
    let current = headings[0];
    for (const h of headings) { if (h.getBoundingClientRect().top <= 130) current = h; }
    links.forEach(a => {
      if (decodeURIComponent(a.hash.slice(1)) === current?.id) a.setAttribute('aria-current', 'true');
      else a.removeAttribute('aria-current');
    });
  }
  addEventListener('scroll', () => { if (!queued) { queued=true; requestAnimationFrame(mark); } }, {passive:true});
  mark();
}

let lightbox, returnFocus;
for (const link of all('.image-link')) link.addEventListener('click', e => {
  if (e.ctrlKey || e.metaKey || e.shiftKey || e.altKey || e.button !== 0) return;
  e.preventDefault();
  if (!lightbox) {
    lightbox = document.createElement('dialog'); lightbox.className='lightbox'; lightbox.setAttribute('aria-label','图片预览');
    const img=document.createElement('img'), toolbar=document.createElement('div'); toolbar.className='lightbox-toolbar';
    const caption=document.createElement('span'); caption.className='lightbox-caption';
    const original=document.createElement('a'); original.textContent='查看原图 ↗'; original.target='_blank'; original.rel='noopener noreferrer';
    const close=document.createElement('button'); close.type='button'; close.textContent='关闭 ✕'; close.addEventListener('click',()=>lightbox.close());
    toolbar.append(caption, original, close); lightbox.append(img, toolbar); document.body.append(lightbox);
    lightbox.addEventListener('click',event=>{if(event.target===lightbox) lightbox.close();});
    lightbox.addEventListener('close',()=>{document.body.style.overflow='';returnFocus?.focus();});
  }
  const source=link.querySelector('img');
  const img=lightbox.querySelector('img'); img.src=source?.currentSrc || link.href; img.alt=source?.alt || '文章图片';
  lightbox.querySelector('.lightbox-caption').textContent=img.alt;
  lightbox.querySelector('a').href=link.href; returnFocus=link;
  document.body.style.overflow='hidden'; lightbox.showModal();
});

for (const block of all('.article-post .highlight')) {
  const code = block.querySelector('code'); if (!code) continue;
  const button = document.createElement('button'); button.className='copyCodeButton'; button.type='button'; button.textContent='复制';
  button.addEventListener('click', async()=>{
    try { await navigator.clipboard.writeText(code.textContent); button.textContent='已复制'; }
    catch { button.textContent='请选中代码复制'; }
    setTimeout(()=>button.textContent='复制',2000);
  });
  block.append(button);
}
const commentButton = $('#load-comments');
if (commentButton) commentButton.addEventListener('click', () => {
  commentButton.disabled=true; commentButton.textContent='正在加载…';
  const script=document.createElement('script'); script.src='https://utteranc.es/client.js'; script.async=true; script.crossOrigin='anonymous';
  script.setAttribute('repo','malusama/malusama.github.io'); script.setAttribute('issue-term','pathname');
  script.setAttribute('theme',`github-${document.documentElement.dataset.userColorScheme}`);
  script.addEventListener('error',()=>{commentButton.disabled=false;commentButton.textContent='加载失败，点击重试';script.remove();});
  script.addEventListener('load',()=>{commentButton.hidden=true;});
  $('#comments-mount').append(script);
});
function setCommentTheme() {
  const frame=$('.utterances-frame');
  frame?.contentWindow.postMessage({type:'set-theme',theme:`github-${document.documentElement.dataset.userColorScheme}`},'https://utteranc.es');
}
addEventListener('onColorSchemeChange',setCommentTheme);
addEventListener('message',event=>{
  const frame=$('.utterances-frame');
  if (event.origin==='https://utteranc.es' && event.source===frame?.contentWindow) setCommentTheme();
});
