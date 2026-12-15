const {styles,keys}=require('./catalog.cjs'),fs=require('fs'),{Resvg}=require('@resvg/resvg-js')
const size=86
for (let i=0;i<4;i++){
 const style=styles[i].id
 let proof=''
 keys.forEach((k,j)=>{
  let file='assets/'+style+'/'+k.id+'.svg'
  let content=fs.readFileSync(file,'utf8')
  const render=new Resvg(content,{fitTo:{mode:'width',value:178},font:{loadSystemFonts:false}}).render()
  const {pixels:p,width:w,height:h}=render
  let ink=0,clipped=false
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let a=p[4*(w*y+x)+3]
    if(a>80){ink++;if(!x||!y||x===w-1||y===h-1)clipped=true}
  }
  if(ink<100||clipped)console.log('Check',file,ink,clipped)
  const url='data:image/png;base64,'+render.asPng().toString('base64')
  proof+='<image x="'+(j%14*size+1)+'" y="'+(Math.floor(j/14)*size+1)+'" width="'+(size-3)+'" height="'+(size-3)+'" href="'+url+'"/>'
 })
 const sheet='<svg xmlns="http://www.w3.org/2000/svg" width="1204" height="1204"><rect width="1204" height="1204" fill="'+(i===3?'#686868':'#c7c9cf')+'"/>'+proof+'</svg>'
 fs.writeFileSync('build/proofs/'+style+'.png',new Resvg(sheet,{font:{loadSystemFonts:false}}).render().asPng())
}
