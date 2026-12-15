// Run from KeyReview. The SVGs and VectorCraft masters are independent of this build script.
const {Resvg}=require('@resvg/resvg-js'),ot=require('opentype.js'),fs=require('fs')
const {keys,styles}=require('./catalog.cjs'),{letters,pictogram}=require('./shapes.cjs'),native=require('./outlines.json')
const font=n=>ot.loadSync('fonts/'+n+'.ttf')
const bold=font('Barlow-Bold'),tag=font('Knewave-Regular')
const dark='#16141a',cream='#fffdf6'
let defs='',ix=0,seed=1
const rand=()=>((seed=seed*16807%2147483647)/2147483647)
const f=n=>Math.round(n*100)/100
const group=(body,extra='')=>'<g '+extra+'>'+body+'</g>'
const layer=(name,body)=>group(body,'id="'+name+'"')
const at=(x,y,c,s=1,r=0)=>group(c,'transform="translate('+f(x)+' '+f(y)+') rotate('+r+') scale('+s+')"')
const path=(d,color,extra='')=>'<path fill="'+color+'" d="'+d+'" '+extra+'/>'
const stroke=(c,w)=>'stroke="'+c+'" stroke-width="'+w+'" stroke-linecap="round" stroke-linejoin="round"'
const line=(d,c,w)=>path(d,'none',stroke(c,w))
const rect=(x,y,w,h,r,c,add='')=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'" '+add+'/>'
const dot=(x,y,r,c)=>'<circle cx="'+f(x)+'" cy="'+f(y)+'" r="'+f(r)+'" fill="'+c+'"/>'
const op=(a,c)=>group(c,'opacity="'+a+'"')
function grad(colors,axis='y'){
 const id='paint'+ix++
 defs+='<linearGradient id="'+id+'" x2="'+(axis==='y'?0:1)+'" y2="'+(axis==='x'?0:1)+'">'+colors.map((color,i)=>'<stop offset="'+f(i/(colors.length-1))+'" stop-color="'+color+'"/>').join('')+'</linearGradient>'
 return 'url(#'+id+')'
}
function clip(d,c){
 const id='trim'+ix++
 defs+='<clipPath id="'+id+'">'+path(d,dark)+'</clipPath>'
 return group(c,'clip-path="url(#'+id+')"')
}
function svg(w,h,art,title=''){
 return '<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'"><title>'+title+'</title><defs>'+defs+'</defs>'+art+'</svg>\n'
}
function outline(font,str,w,h,slant=0){
 const p=font.getPath(str,0,0,100),b=p.getBoundingBox(),s=Math.min(w/(b.x2-b.x1),h/(b.y2-b.y1))
 for(const cmd of p.commands)for(const n of ['','1','2']){
  if(cmd['x'+n]==null) continue
  const y=(cmd['y'+n]-(b.y1+b.y2)*.5)*s
  cmd['x'+n]=(cmd['x'+n]-(b.x1+b.x2)*.5)*s-y*slant
  cmd['y'+n]=y
 }
 return p.toPathData(2)
}
function baseline(k){
 if(k.mark==='_')return 25
 if(["'",'"','`','´','¨','^','*'].includes(k.mark))return -18
 if([',','.','、','。'].includes(k.mark))return 18
 return 0
}
function legend(k,color,sz,heavy=false){
 if(k.icon)return at(0,0,pictogram(k.icon,color),sz/100)
 const shape=native[heavy?'heavy':'medium'][k.mark]
 if(!shape)throw Error('No symbol for '+k.id)
 return at(0,baseline(k),path(shape,color),sz/100)
}
// Trace the outside of the glyph's expanded silhouette. Interior counters stay printed.
function dieCut(art,graffiti){
 const n=300,render=new Resvg(svg(n,n,at(150,150,art)),{font:{loadSystemFonts:false}}).render()
 const data=render.pixels,edges=new Map()
 const filled=p=>data[4*p+3]>105
 for(let p=n;p<n*(n-1);p++)if(filled(p)){
   if(!filled(p-n))edges.set(p,p+1)
   if(!filled(p+1))edges.set(p+1,p+1+n)
   if(!filled(p+n))edges.set(p+n+1,p+n)
   if(!filled(p-1))edges.set(p+n,p)
 }
 let pts=[]
 while(edges.size){
  const loop=[]
  let p=edges.keys().next().value
  while(edges.has(p)){loop.push([p%n-150,Math.floor(p/n)-150]);const prev=p;p=edges.get(p);edges.delete(prev)}
  if(loop.length>pts.length)pts=loop
 }
 if(pts.length<50)throw Error('Missing silhouette')
 const cnt=Math.round(pts.length/(graffiti?17:11))
 const sampled=Array.from({length:cnt},(_,i)=>{
   const index=Math.floor(i*pts.length/cnt)
   const a=[0,0]
   for(let j=-4;j<=4;j++){const v=pts[(index+j+pts.length)%pts.length];a[0]+=v[0]/9;a[1]+=v[1]/9}
   if(graffiti){let extra=i%3===0?7+rand()*9:rand()*4-4;let len=Math.hypot(...a)||1;a[0]+=extra*a[0]/len;a[1]+=extra*a[1]/len}
   return a.map(f)
 })
 if(graffiti)return 'M'+sampled.join('L')+'Z'
 const midpoint=i=>sampled[i].map((v,j)=>f(.5*(v+sampled[(i+1)%cnt][j])))
 return 'M'+midpoint(cnt-1)+sampled.map((p,i)=>'Q'+p+' '+midpoint(i)).join('')+'Z'
}
function blob(i,rough){
 let ring=[]
 const n=rough?28:14
 for(let j=0;j<n;j++){
  let a=j*2*Math.PI/n,r=rough?(j%2?.96:1.03)+rand()*.09:.97+.055*rand()
  let x=Math.sign(Math.cos(a))*Math.pow(Math.abs(Math.cos(a)),i%2?.69:.87)
  let y=Math.sign(Math.sin(a))*Math.pow(Math.abs(Math.sin(a)),i%2?.69:.87)
  if(rough)x-=.13*y
  ring.push([f(114*x*r),f(90*y*r)])
 }
 if(rough)return 'M'+ring.join('L')+'Z'
 const m=j=>ring[j].map((k,idx)=>f(.5*(k+ring[(j+1)%n][idx])))
 return 'M'+m(n-1)+ring.map((pt,j)=>'Q'+pt+' '+m(j)).join('')+'Z'
}
function weather(c){
 let flecks='',scratch='',screen=''
 for(let n=0;n<132;n++){
  let x=f(rand()*245-120),y=f(rand()*206-104)
  flecks+='M'+x+' '+y+'l'+f(rand()*5+.3)+' '+f(-rand()*2.4)+'l-2 '+f(rand()*2.1)+'Z'
 }
 for(let j=0;j<11;j++)scratch+='M'+f(rand()*201-115)+' '+f(rand()*180-90)+'l'+f(7+rand()*42)+' '+f(rand()*17-26)+'l-11 2Z'
 let x=rand()>.5?62:-62,y=rand()>.5?40:-40
 for(let j=-6;j<7;j++)for(let k=-6;k<7;k++){
  let d=Math.hypot(j,k)
  if(d<6)screen+=dot(x+j*5,y+k*5,(6-d)*.4,c)
 }
 for(let i=0;i<59;i++)screen+=dot(-x+rand()*60-30,-y+rand()*56-28,.24+rand()**3*2,c)
 return op(.52,screen)+op(.57,path(flecks,cream))+op(.29,path(scratch,cream))
}
function vinyl(){
 const x=rand()*122-60
 return op(.1,path('M-130 16Q-70 -32 138 -37V-120H-130Z','#fff'))+
 op(.1,path('M-129 -23Q-61 -72 120 -75Q-70 -70 -129 -14Z','#fff'))+
 op(.18,at(x,0,path('M0 -115L1 -35L-2 22L4 110L-1 64L-4 32L-2 16L-1 -46Z',grad(['#331823','#fff','#fff'],'x')),1,Math.floor(rand()*70)-35))
}
const pop=['#aa85ff','#ff7d3e','#ff69bc','#baf643','#1262ff','#ffe824','#62d8fb','#fa575c','#bb91ff','#c4f642','#ff5fb8','#51e7b7','#ff932e','#ff7fc1','#ffe020','#7cafff']
const dirt=['#a985ff','#ff5323','#ff3f98','#c8fc14','#1262ff','#ffec35','#10d9e7','#ff534a','#b487ff','#dbf625','#ff3589','#45e6b3','#ff761a','#ff66ad','#ffd521','#8ab3ff']
const symbolSizing={'!':166,'@':151,'#':145,'$':144,'%':141,'^':170,'&':155,'*':193,'(':145,')':145,'/':135,'\\':135,'?':157,'~':165,'_':156,'+':160,'=':164,'-':225,'|':137,'.':274,',':266,"'":203,'"':210,';':195,':':205,'`':263,'´':263,'¨':190,'[':141,']':141,'{':140,'}':140,'<':156,'>':156,'。':190,'、':185,'・':212}
function sticker(k,i,rough){
 let palette=rough?dirt:pop
 let ci=(i+(k.group==='Numpad'?6:0))%16,base=palette[ci],fg=ci===4?cream:dark
 let art='',d='',lettersOrNumber=(k.group==='Letters'||k.group==='Numbers'||(k.group==='Numpad'&&/^\d$/.test(k.mark)))
 if(lettersOrNumber){
  if(rough){
    const g=outline(tag,k.mark,157,147,.04)
    art=path(g,fg)+ (k.mark==='0'?line('M-54 52L54 -54',fg,10):'')
    d=dieCut(path(g,fg,stroke(fg,38)),true)
    art=op(.35,at(-1.5,1,art))+art
  }else{
    const g=letters[k.mark]
    art=line(g,fg,35)
    d=dieCut(line(g,fg,73),false)
  }
 }else{
  d=blob(i,rough)
  if(k.group==='Function'){
    let face=rough?tag:bold
    art=path(outline(face,k.mark,160,90),fg,rough?'':stroke(fg,2))
  }else{
    let size=k.icon?128:(symbolSizing[k.mark]||145)
    const char=native.heavy[k.mark]
    if(!k.icon){
      // Bound even multi-character or unusually wide legends to the printable area.
      const bounds=char.match(/-?\d+\.\d+/g).map(Number)
      const mx=Math.max(...bounds.filter((_,idx)=>idx%2===0).map(Math.abs))
      const my=Math.max(...bounds.filter((_,idx)=>idx%2===1).map(Math.abs))
      size=Math.min(size,7600/mx,5850/my)
    }
    art=legend(k,fg,size,true)
  }
  if(rough)art=group(art,'transform="skewX(-7) rotate(-4)"')
 }
 const border=rough?'#f8f4e9':'#fffdf9'
 const cut=at(0,1,path(d,dark,stroke(rough?'#232222':'#b4aba9',23)))+path(d,border,stroke(border,22))
 const face=path(d,base,stroke(dark,rough?3.6:4.4))
 const finish=rough?weather(fg):vinyl()
 return layer('Die-cut',cut)+layer('Color',face)+layer('Legend',art)+layer(rough?'Distress':'Gloss',clip(d,finish))
}

const palette=[
 ['#052890','#136bff','#2a75ff','#134aed','#56afff',cream],
 ['#a6a19b','#f3efe9','#ffffff','#e4e0da','#ffffff','#151515'],
 ['#ba2e08','#ff7736','#ff813a','#ff4b0b','#ffbb75','#141213']
]
function fitNative(str,size,w,h,weight='medium'){
 let d=native[weight][str]
 const bounds=d.match(/-?\d+\.\d+/g).map(Number)
 const mx= Math.max(...bounds.filter((_,idx)=>idx%2===0).map(Math.abs))
 const my= Math.max(...bounds.filter((_,idx)=>idx%2===1).map(Math.abs))
 let mul=Math.min(size/100,w/(2*mx),h/(2*my))
 return {d,s:f(mul*100)/100,x:mx*mul,y:my*mul}
}
function pocket(k){
 const color=k.id==='letter-k'||k.id==='escape'||k.group==='Numbers'||k.id==='return'||k.id==='pad-enter'?2:
  (k.group==='Modifiers'&&!k.id.startsWith('command'))||k.group==='Navigation'||k.group==='System'?0:1
 const [deep,rim,light,low,hi,fg]=palette[color]
 const w=k.id==='space'?278:160
 const body=rect(0,4,w,160,38,grad([deep,rim,deep,deep,rim,deep],'x'))+
 rect(1,2,w-2,152,37,grad([hi,rim,low,deep]))+rect(3,1,w-6,142,35,grad([hi,light,low,low,rim]))+
 rect(6,4,w-12,135,33,grad([light,low]))+rect(12,9,w-24,126,31,grad([low,light]))+
 rect(14,11,w-28,122,30,grad([light,low],'xy'))+op(.7,path('M17 19Q22 11 35 10H68L39 12Q24 13 17 19Z',hi))
 let symbol
 if (k.icon) symbol=legend(k,fg,82)
 else if(k.id==='letter-k')symbol=at(-37,-38,line('M18 7V93M21 57L81 7M43 41L84 93',fg,13),.75)
 else if(k.master==='Shift')symbol=at(-35,-35,line('M50 5L97 53H73V93H27V53H3Z',fg,8),.7)
 else if(k.master==='Command')symbol=at(-35,-35,line('M15 32H84A15 15 0 1 0 69 17V83A15 15 0 1 0 84 68H16A15 15 0 1 0 31 83V17A15 15 0 1 0 16 32Z',fg,8),.7)
 else {const b=fitNative(k.mark,k.caption?82:94,112,k.caption?66:79);symbol=at(0,baseline(k)*.75,path(b.d,fg),b.s)}
 const label=k.caption?at(w/2,116,path(outline(bold,k.caption,113,15),fg)):''
 return svg(w+10,174,at(5,5,layer('Shell',body)+layer('Legend',at(w/2,k.caption?68:72,symbol)+label)),k.label)
}
function classic(k){
 let w=k.id==='space'?186:k.id==='caps-lock'?156:k.caption?112:70
 const black=k.group==='Modifiers',esc=k.id==='escape'
 const [top,low,fg]=black?['#292929','#171717','#fff']:esc?['#74e4c6','#32ba99','#212121']:['#ffffff','#bdbdbf','#212121']
 const body=rect(0,2,w,70,5,low)+op(.26,rect(0,2,w,70,5,grad(['#000','#999','#999','#000'],'x')))+rect(0,0,w,63,5,grad([top,low]),stroke(black?'#494949':'#c9c9c9',.6))+
 op(.3,line('M5 1H'+(w-5),cream,.7))+op(.17,line('M5 62H'+(w-5),'#000',1))
 let c=''
 if(k.caption){
   let sym=fitNative(k.mark,20,w-16,24),cap=fitNative(k.caption,16,w-16,20)
   c=at(w-8-sym.x,16,path(sym.d,fg),sym.s)+at(w-8-cap.x,48,path(cap.d,fg),cap.s)
   if(k.id==='caps-lock')c+=dot(12,12,4.5,'#67ddbf')
 }else if(k.icon)c=at(w/2,32,legend(k,fg,33))
 else {const b=fitNative(k.mark,30,w-8,45);c=at(w/2,31.5+baseline(k)*.36,path(b.d,fg),b.s)}
 return svg((w+6)*3,234,at(9,9,layer('Aluminium',body)+layer('Legend',c),3),k.label)
}
for(const style of styles){
 const dir='assets/'+style.id
 fs.mkdirSync(dir,{recursive:true})
 keys.forEach(key=>{
   const i=require('./palette.json')[key.id]
   defs='';ix=0;seed=817+i*4253
   let file=dir+'/'+key.id+'.svg'
   if((style.id==='pop-chat'||style.id==='back-alley')&&key.master){
     const master='build/masters/'+(style.id==='pop-chat'?'Pop-Chat':'Back-Alley')+'/'+key.master+'.svg'
     fs.copyFileSync(master,file)
     return
   }
   const content=style.id==='classic'?classic(key):style.id==='pocket-press'?pocket(key):svg(316,316,at(158,158,sticker(key,i,style.id==='back-alley')),key.label)
   if(/NaN|undefined|Infinity|<text|<image/.test(content))throw Error(file)
   fs.writeFileSync(file,content)
 })
 console.log(style.name,keys.length)
}
