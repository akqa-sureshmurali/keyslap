const {styles,keys}=require('./catalog.cjs'),fs=require('fs'),{Resvg}=require('@resvg/resvg-js'), {execFile}=require('child_process')
const queue=styles.flatMap(s=>keys.map(k=>s.id+'/'+k.id))
function pixels(file){
 const body=fs.readFileSync(file,'utf8')
 if(/<image|<text|NaN/.test(body))throw Error(file)
 return new Resvg(body,{fitTo:{mode:'width',value:150},font:{loadSystemFonts:false}}).render().pixels
}
const errors=[]
async function verify(){
 while(queue.length){
  const file=queue.pop(),dest='build/proofs/roundtrip/'+file+'.svg'
  fs.mkdirSync(require('path').dirname(dest),{recursive:true})
  const output=await require('util').promisify(execFile)('vectorcraft-cli',['--safe-mode','convert','assets/'+file+'.vectorcraft',dest])
  const {warnings}=JSON.parse(output.stdout)
  if(warnings?.length) console.log(file,warnings)
  const a=pixels('assets/'+file+'.svg'),b=pixels(dest)
  if(a.length!==b.length||!b.some(v=>v))throw Error(file)
  const error=a.reduce((sum,v,i)=>sum+Math.abs(b[i]-v),0)/a.length
  errors.push({file,error})
 }
}
Promise.all([verify(),verify(),verify()]).then(()=>console.log(errors.length,errors.sort((a,b)=>b.error-a.error).slice(0,8)))
