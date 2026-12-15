'use strict'
const $=id=>document.getElementById(id),all=s=>Array.from(document.querySelectorAll(s))
const {styles,keys,groups}=window.catalog
const paths={
 grid:'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
 compare:'M3 5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2ZM12 3v18',
 flag:'M5 21V4c5-4 9 4 15 0v10c-6 4-10-4-15 0',
 download:'M12 3v12m-5-5 5 5 5-5M4 16v4h16v-4',
 search:'M17.5 10.5a7 7 0 1 1-14 0 7 7 0 0 1 14 0ZM16 16l5 5',
 shuffle:'M3 6h3q3 0 6 6t6 6h3m-3-3 3 3-3 3M3 18h3q2 0 4-3m4-6q2-3 4-3h3m-3-3 3 3-3 3',
 filter:'M3 6h6m4 0h8M3 17h10m4 0h4M9 4v4h4V4zM13 15v4h4v-4z',
 left:'M15 6l-6 6 6 6',right:'M9 6l6 6-6 6',down:'M6 9l6 6 6-6',close:'M6 6l12 12M6 18 18 6'
}
const icon=id=>'<svg class="ico" aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linejoin="round" stroke-linecap="round"><path d="'+paths[id]+'"/></svg>'
all('[data-i]').forEach(el=>el.outerHTML=icon(el.dataset.i))
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
const route=(s,k)=>styles[s].id+'/'+k.id
const img=(s,k,lazy=false)=>'<img '+(lazy?'loading="lazy" ':'')+'alt="" class="'+(s<2?'vinyl':'cap')+'" src="assets/'+route(s,k)+'.svg">'
const byID=id=>keys.find(k=>k.id===id)
const pressed=(el,on)=>el.setAttribute('aria-pressed',on)
const modeButtons=all('[data-view]')
const chords=[['shift-left','command-left','letter-k'],['option-left','command-left','escape'],['shift-left','command-left','digit-4'],['control-left','command-left','letter-q'],['shift-left','command-left','letter-z'],['option-left','command-left','letter-v']]
const palette=[['Paper','#fff'],['Charcoal','#23252c'],['Sky','#a4ceff'],['Transparency','repeating-conic-gradient(#d6d6d8 0 25%, #fff 0 50%) 0 0 / 14px 14px']]
let view='library',pack=0,combo=0,records={},results=[],index=0,current=0,queue=[],timer,stored=true
const storageKey='keypress.review.v1'
try{records=JSON.parse(localStorage.getItem(storageKey)||'{}')||{}}catch{stored=false}
const valid=new Set(styles.flatMap((_,i)=>keys.map(k=>route(i,k))))
records=Object.fromEntries(Object.entries(records).filter(([id])=>valid.has(id)))
function tell(msg){
 clearTimeout(timer); $('toast').textContent=msg; $('toast').hidden=false
 timer=setTimeout(()=>$('toast').hidden=true,3800)
}
function count(){
 const total=Object.values(records).filter(r=>r.flag).length
 $('counter').textContent=total;$('counter').classList.toggle('active',!!total)
}
function save(id,record){
 if(!record.flag&&!record.note) delete records[id]
 else records[id]=record
 try{localStorage.setItem(storageKey,JSON.stringify(records)); stored=true}catch{stored=false}
 count()
}
function toggle(id){
 const r=records[id]||{note:''}
 save(id,{...r,flag:!r.flag})
}
function hero(){
 const style=styles[pack]
 $('hero').dataset.theme=pack
 $('edition').textContent=view==='library'?'Mac  ·  Pack 0'+(pack+1)+' / 04':'Keyslap for Mac'
 $('title').textContent=view==='library'?style.name:view==='compare'?'Compare':'Flagged'
 $('about').textContent=view==='library'?style.about:view==='compare'?'One key across all four styles.':'Review your selections and export edit requests.'
 $('packs').hidden=view!=='library'
 $('chord').className=pack<2?'':'hardware '+style.id
 $('chord').innerHTML=chords[combo].map(id=>img(pack,byID(id))).join('')
 $('chord').setAttribute('aria-label',chords[combo].map(id=>byID(id).label).join(' + '))
 $('chord').getAnimations({subtree:true}).forEach(a=>a.cancel())
 if(!matchMedia('(prefers-reduced-motion: reduce)').matches)
  all('#chord img').forEach((el,i)=>el.animate([{scale:'.73',opacity:0},{scale:'1.06',opacity:1},{scale:'1'}],{duration:260,delay:65*i,fill:'backwards'}))
 all('#packs button').forEach((b,s)=>pressed(b,s===pack))
 modeButtons.forEach(b=>pressed(b,b.dataset.view===view))
}
$('shuffle').onclick=()=>{combo=(combo+1)%chords.length;hero()}
styles.forEach((s,i)=>{
 const b=document.createElement('button')
 b.innerHTML=img(i,byID('letter-k'))+s.name
 b.onclick=()=>{pack=i;hero();render()}
 $('packs').append(b)
})
modeButtons.forEach(b=>b.onclick=()=>{view=b.dataset.view;hero();render()})
groups.forEach(g=>$('group').add(new Option(g,g)))
function background(i){
 document.documentElement.style.setProperty('--back',palette[i][1])
 document.documentElement.style.setProperty('--fg',i===1?'white':'#18171b')
 all('.swatches button').forEach(b=>pressed(b,b.dataset.bg==i))
}
all('.swatches').forEach(row=>palette.forEach(([name,bg],i)=>{
 const b=document.createElement('button')
 b.dataset.bg=i;b.title=name;b.setAttribute('aria-label',name+' background');b.style.background=bg;b.onclick=()=>background(i);row.append(b)
}))
function match(k,q){
 if(!q)return true
 if(/^f[0-9]+$/.test(q))return k.id===q
 if(['shift','cmd','command','option','opt','ctrl'].includes(q)&&k.group!=='Modifiers')return false
 if(q.length===1)return [k.mark,k.label,...k.aliases.split(' ')].some(word=>word.toLowerCase()===q)
 return [k.id,k.id.replaceAll('-',' '),k.label,k.mark,k.caption,k.aliases,k.group].join(' ').toLowerCase().includes(q)
}
function card({k,s},j){
 const id=route(s,k),label=esc(k.label),flagged=!!records[id]?.flag
 const title=label+' · '+styles[s].name
 return '<article class="card '+(view==='library'?'':'annotated')+'" style="--r:'+[-7,5,-3,7,-5,3,-4,2][j%8]+'deg">'+
 '<button class="inspect" data-open="'+j+'" aria-label="Inspect '+title+'"><span>'+label+'</span>'+img(s,k,true)+(view==='library'?'':'<em>'+styles[s].name+'</em>')+'</button>'+
 '<button class="flag" data-flag="'+j+'" aria-label="Flag '+title+'" title="Flag for review" aria-pressed="'+flagged+'">'+icon('flag')+'</button></article>'
}
function render(){
 const q=$('query').value.trim().toLowerCase(),group=$('group').value
 const matches=keys.filter(k=>(!group||k.group===group)&&match(k,q))
 results=matches.flatMap(k=>(view==='library'?[pack]:[0,1,2,3]).map(s=>({s,k}))).filter(({k,s})=>view!=='flagged'||records[route(s,k)]?.flag)
 $('library').className=view
 const n=view==='flagged'?results.length:matches.length
 $('count').textContent=n+(view==='flagged'?(n===1?' design':' designs'):(n===1?' key':' keys'))+(view==='compare'?' × 4 styles':'')
 if(results.length){$('library').innerHTML=results.map(card).join('');return}
 const noFlags=view==='flagged'&&!Object.values(records).some(r=>r.flag)
 $('library').innerHTML='<div class="empty"><h3>'+(noFlags?'Nothing flagged yet':'No matching keys')+'</h3><p>'+(noFlags?'Use the flag on a key or add an edit request.':'Try a different name, symbol or category.')+'</p><button class="reset">'+(noFlags?'Browse library':'Clear filters')+'</button></div>'
 $('library').querySelector('.reset').onclick=()=>{if(noFlags)view='library';$('query').value='';$('group').value='';hero();render()}
}
function filterChanged(){
 if($('tools').getBoundingClientRect().top<=0)$('tools').scrollIntoView({block:'start'})
 render()
}
$('query').oninput=filterChanged;$('group').onchange=filterChanged
$('library').onclick=e=>{
 const btn=e.target.closest('button')
 if(!btn)return
 if(btn.dataset.flag!==undefined){
  const {s,k}=results[+btn.dataset.flag],id=route(s,k)
  toggle(id);pressed(btn,!!records[id]?.flag)
  if(view==='flagged')render()
  if(!stored)tell('Browser storage unavailable. Export before leaving.')
 }else if(btn.dataset.open!==undefined){
  const selected=results[+btn.dataset.open]
  queue=[...new Set(results.map(r=>r.k))]
  index=queue.indexOf(selected.k);current=selected.s
  inspect();$('detail').showModal()
 }
}
function status(){
 const r=records[route(current,queue[index])]
 pressed($('flag'),!!r?.flag)
 $('flag').innerHTML=icon('flag')+(r?.flag?'Flagged':'Flag key')
 $('save').textContent=!stored?'Session only. Export before leaving.':r?.flag?'Saved in this browser':r?.note?'Draft excluded from export':'Notes flag this key'
}
function inspect(){
 const k=queue[index],id=route(current,k)
 $('category').textContent=k.group
 $('position').textContent=(index+1)+' of '+queue.length
 $('keyname').textContent=k.label
 $('packname').textContent=styles[current].name
 $('art').innerHTML=img(current,k)
 $('variants').innerHTML=styles.map((s,i)=>'<button title="'+s.name+'" aria-label="'+s.name+'" aria-pressed="'+(i===current)+'" data-pack="'+i+'">'+img(i,k)+'</button>').join('')
 for(const [name,ext] of [['svg','svg'],['native','vectorcraft']]){
  $(name).href='assets/'+id+'.'+ext
  $(name).download=id.replace('/','-')+'.'+ext
 }
 $('note').value=records[id]?.note||''
 status()
}
$('variants').onclick=e=>{
 const btn=e.target.closest('button');if(!btn)return
 current=+btn.dataset.pack;inspect();$('variants').children[current].focus({preventScroll:true})
}
$('note').oninput=()=>{const id=route(current,queue[index]); save(id,{flag:true,note:$('note').value});status()}
$('flag').onclick=()=>{toggle(route(current,queue[index]));status()}
function move(n){
 index=(index+n+queue.length)%queue.length
 if(view==='flagged'&&!records[route(current,queue[index])]?.flag)current=results.find(r=>r.k===queue[index]).s
 inspect()
}
$('prev').onclick=()=>move(-1);$('next').onclick=()=>move(1)
$('close').onclick=()=>$('detail').close()
$('detail').onclick=e=>{
 const box=e.currentTarget.getBoundingClientRect()
 if(e.clientX<box.left||e.clientX>box.right||e.clientY<box.top||e.clientY>box.bottom)e.currentTarget.close()
}
function zoom(on){
 $('detail').classList.toggle('zoom',on)
 pressed($('art'),on)
 const label=on?'Show review controls':'Enlarge artwork'
 $('art').title=label;$('art').setAttribute('aria-label',label)
}
$('art').onclick=()=>zoom(!$('detail').classList.contains('zoom'))
$('detail').onclose=()=>{
 zoom(false)
 if(view==='flagged')render()
 else all('[data-flag]').forEach(b=>{const {s,k}=results[+b.dataset.flag];pressed(b,!!records[route(s,k)]?.flag)})
}
document.addEventListener('keydown',e=>{
 if(e.metaKey||e.ctrlKey||e.altKey||['INPUT','TEXTAREA','SELECT'].includes(e.target.tagName))return
 if($('detail').open){
  if(['ArrowRight','ArrowLeft'].includes(e.key)){e.preventDefault();move(e.key==='ArrowRight'?1:-1)}
 }else if(e.key==='/'){e.preventDefault();$('query').focus()}
})
$('export').onclick=()=>{
 const requests=[]
 styles.forEach((s,i)=>keys.forEach(k=>{
  const id=route(i,k),r=records[id]
  if(r?.flag)requests.push('## '+s.name+' / '+k.label+'\n\n- `assets/'+id+'.svg`\n- `assets/'+id+'.vectorcraft`\n\n'+(r.note?.trim()||'Flagged for review.'))
 }))
 if(!requests.length){tell('Flag a key or add an edit request before exporting.');return}
 const content='# Keyslap edit requests\n\n'+requests.join('\n\n')+'\n'
 const a=document.createElement('a')
 a.href=URL.createObjectURL(new Blob([content],{type:'text/markdown;charset=utf-8'}))
 a.download='Keyslap-review.md';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
}
background(0);count();hero();render()
