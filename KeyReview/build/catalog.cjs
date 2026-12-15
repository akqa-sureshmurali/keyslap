const styles = [
  {id:'pop-chat', name:'Pop Chat', about:'Glossy vinyl, bold colors and die-cut letters.'},
  {id:'back-alley', name:'Back Alley', about:'Chisel marks, torn edges and flecks of ink.'},
  {id:'pocket-press', name:'Pocket Press', about:'Molded keycaps in cobalt, ivory and orange.'},
  {id:'classic', name:'Classic', about:'The original brushed silver and dark Mac keycaps.'}
]
const keys=[]
function add(group,id,label,mark,caption='',aliases='',master='',icon=''){
  keys.push({group,id,label,mark,caption,aliases,master,icon})
}
for(const c of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ')add('Letters','letter-'+c.toLowerCase(),c,c,'','',['A','K'].includes(c)?c:'')
for(const c of '1234567890')add('Numbers','digit-'+c,c,c)
const modifiers=[['command','⌘','cmd','Command'],['shift','⇧','', 'Shift'],['option','⌥','opt'],['control','⌃','ctrl']]
for(const side of ['left','right']) {
  for(const [name,mark,aliases,master] of modifiers){
    const label=side[0].toUpperCase()+side.slice(1)+' '+name[0].toUpperCase()+name.slice(1)
    add('Modifiers',name+'-'+side,label,mark,name,aliases,master)
  }
  if(side==='left'){
    add('Modifiers','caps-lock','Caps Lock','⇪','caps lock')
    add('Modifiers','fn','Fn','fn','function','function key')
    add('Modifiers','globe','Globe','globe','','input language fn emoji','','globe')
  }
}
for(const row of [
 ['escape','Escape','⎋','escape','esc','Esc'],['return','Return','↩','return','enter','Return'],
 ['tab','Tab','⇥','tab'],['space','Space','␣','space','spacebar'],
 ['delete','Delete','⌫','delete',''],['forward-delete','Forward Delete','⌦','delete','del'],
 ['home','Home','↖','home'],['end','End','↘','end'],['page-up','Page Up','⇞','page up','pgup'],
 ['page-down','Page Down','⇟','page down','pgdn'],['help','Help','?','help'],
 ['arrow-left','Left Arrow','←'],['arrow-up','Up Arrow','↑'],['arrow-down','Down Arrow','↓'],['arrow-right','Right Arrow','→']
])add('Navigation',...row)
const symbols=[
 ['Grave','`','Tilde','~'],['Minus','-','Underscore','_'],['Equals','=','Plus','+'],
 ['Left bracket','[','Left brace','{'],['Right bracket',']','Right brace','}'],
 ['Backslash','\\','Pipe','|'],['Semicolon',';','Colon',':'],['Apostrophe',"'","Double quote",'"'],
 ['Comma',',','Less than','<'],['Period','.','Greater than','>'],['Slash','/','Question mark','?']
]
for(const [a,b,c,d] of symbols){
  add('Symbols',a.toLowerCase().replaceAll(' ','-'),a,b,'','punctuation '+(a==='Apostrophe'?'single quote':a==='Grave'?'backtick':a==='Period'?'dot':''))
  add('Symbols',c.toLowerCase().replaceAll(' ','-'),c,d,'','shift '+b+' shifted punctuation')
}
;['Exclamation','At','Hash','Dollar','Percent','Caret','Ampersand','Asterisk','Left paren','Right paren'].forEach((name,i)=>{
  add('Symbols',name.toLowerCase().replaceAll(' ','-'),name,'!@#$%^&*()'[i],'','shift '+(i+1)%10+' shifted punctuation '+(['bang','at sign','number pound','','','','and','star','parenthesis','parenthesis'][i]))
})
for(let i=1;i<=20;i++)add('Function','f'+i,'F'+i,'F'+i)
for(const c of '7894561230')add('Numpad','pad-'+c,'Keypad '+c,c,'','num pad numeric keypad '+c)
for(const [key,mark,cap,alias=''] of [
 ['Clear','⌧','clear'],['Equals','='],['Divide','/','','÷'],['Multiply','*','','×'],['Minus','−','','- subtract'],['Plus','+','','add'],['Decimal','.','','period'],['Enter','⌤','enter'],['Comma',',']
])add('Numpad','pad-'+key.toLowerCase().replace(' ','-'),'Keypad '+key,mark,cap,'num pad numeric keypad '+alias)
for(const [id,label,aliases] of [
 ['brightness-down','Brightness Down','dim display'],['brightness-up','Brightness Up','screen display'],
 ['mission','Mission Control','expose'],['launchpad','Launchpad','apps'],['spotlight','Spotlight','search'],
 ['dictation','Dictation','mic microphone'],['focus','Focus','do not disturb dnd moon'],
 ['keyboard-down','Keyboard Light Down','backlight illumination'],['keyboard-up','Keyboard Light Up','backlight illumination'],
 ['previous','Previous Track','rewind back'],['play','Play / Pause','media'],['next','Next Track','forward skip'],
 ['mute','Mute','sound'],['volume-down','Volume Down','sound'],['volume-up','Volume Up','sound'],
 ['eject','Eject','disc'],['power','Power','on off'],['lock','Lock Screen','padlock'],['touch','Touch ID','fingerprint'],
 ['sleep','Sleep','screensaver'],['show-desktop','Show Desktop','desktop'],['screenshot','Screenshot','capture'],['emoji','Emoji','smile']
])add('System',id,label,id,'',aliases,'',id)
for(const [id,label,mark,alias] of [
 ['iso-section','Section','§','iso'],['iso-plus-minus','Plus Minus','±','iso'],['iso-extra','ISO Extra','<>','angle brackets'],
 ['iso-return','ISO Return','↵','enter'],['sterling','Pound Sterling','£','uk gbp'],['euro','Euro','€','euro currency'],
 ['yen','Yen','¥','jis'],['kana','Kana','かな','jis hiragana'],['eisu','Eisu','英数','jis alphanumeric'],['jis-ro','JIS Ro','ろ','underscore'],
 ['jis-caret','JIS Caret','^','jis'],['jis-at','JIS At','@','jis'],['jis-colon','JIS Colon',':','jis'],
 ['jis-comma','JIS Comma','、','jis'],['jis-period','JIS Period','。','jis'],['jis-dot','JIS Middle Dot','・','jis'],
 ['jis-open','JIS Open Quote','「','jis'],['jis-close','JIS Close Quote','」','jis'],['jis-long','JIS Prolonged Sound','ー','jis'],
 ['acute','Acute','´','accent'],['diaeresis','Diaeresis','¨','umlaut'],['micro','Micro','µ','mu'],
])add('International',id,label,mark,'',alias)
const groups=[...new Set(keys.map(k=>k.group))]
if(keys.length!==new Set(keys.map(k=>k.id)).size)throw Error('Duplicate key ID')
module.exports={styles,keys,groups}
if(require.main===module){
 const fs=require('fs')
 fs.writeFileSync('site/catalog.js','window.catalog = '+JSON.stringify({styles,keys,groups},null,2)+';\n')
 fs.writeFileSync('build/labels.json',JSON.stringify([...new Set(keys.flatMap(k=>[k.icon?'':k.mark,k.caption]).filter(Boolean))]))
 console.log(keys.length,groups.map(g=>[g,keys.filter(k=>k.group===g).length]))
}
