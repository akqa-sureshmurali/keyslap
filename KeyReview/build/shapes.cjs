// Centered, single-stroke alphabets for the vinyl set. Each stroke is independently editable.
const letters={
 B:'M-45 59V-59H7C54 -60 55 -3 6 -3H-42H9C63 -3 58 59 9 59Z',
 C:'M45 -43C5 -85 -51 -52 -51 3C-51 53 5 83 47 39',
 D:'M-45 59V-59H-15C75 -59 75 59 -15 59Z',
 E:'M42 -59H-41V59H44M-41 0H30',
 F:'M-41 59V-59H43M-41 0H26',
 G:'M42 -43C-3 -80 -55 -52 -55 0C-55 57 2 78 48 42V6H12',
 H:'M-48 -59V59M48 -59V59M-47 0H47',
 I:'M-33 -59H33M0 -59V59M-33 59H33',
 J:'M-12 -59H44M26 -59V22Q26 59 -8 59Q-41 59 -43 28',
 L:'M-37 -59V59H46',
 M:'M-63 58L-54 -58L0 22L54 -58L62 58',
 N:'M-47 58V-59L47 59V-59',
 O:'M0 -60C73 -60 73 60 0 60C-73 60 -73 -60 0 -60Z',
 P:'M-41 59V-59H5C64 -59 64 12 6 12H-40',
 Q:'M-4 -61C67 -61 67 54 -4 54C-75 54 -75 -61 -4 -61ZM12 21L54 64',
 R:'M-43 59V-59H6C62 -59 62 9 6 9H-41M3 9L48 59',
 S:'M39 -46C16 -68 -39 -64 -39 -31C-39 5 44 -9 44 27C44 62 -12 71 -43 44',
 T:'M-49 -59H49M0 -58V59',
 U:'M-47 -59V12C-47 77 47 77 47 12V-59',
 V:'M-53 -59L-1 59L54 -59',
 W:'M-70 -59L-46 59L0 -16L46 59L70 -59',
 X:'M-49 -59L49 59M49 -59L-49 59',
 Y:'M-51 -59L0 6L51 -59M0 6V59',
 Z:'M-45 -59H46L-46 59H47',
 1:'M-33 -34L7 -59V59M-30 59H42',
 2:'M-40 -27C-35 -71 37 -69 38 -29C38 2 -33 30 -43 59H45',
 3:'M-38 -45C-7 -73 37 -60 37 -32Q37 -2 -3 -2Q42 -4 42 28C42 63 -12 71 -41 44',
 4:'M22 59V-59H7L-52 22H48',
 5:'M38 -59H-31L-39 -3C-12 -22 40 -17 40 24C40 63 -11 70 -43 47',
 6:'M34 -51C-8 -73 -51 -41 -43 22C-39 71 40 71 40 24C40 -16 -18 -19 -42 8',
 7:'M-42 -59H46L-15 58',
 8:'M0 0C-48 0 -50 -59 0 -59C50 -59 48 0 0 0C54 0 54 60 0 60C-54 60 -54 0 0 0Z',
 9:'M-29 54C12 71 50 42 43 -20C39 -71 -42 -73 -42 -23C-42 15 17 20 41 -9',
 0:'M0 -60C60 -60 60 60 0 60C-60 60 -60 -60 0 -60ZM-33 33L34 -33'
}
// Original system icons drawn on a 100 unit grid.
const fan=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const sun=(big)=>'<circle r="'+(big?23:15)+'"/>'+fan(8,i=>'<path transform="rotate('+i*45+')" d="M0 '+(big?34:25)+'V'+(big?46:33)+'"/>')
const icons={
 globe:'<circle r="43"/><ellipse rx="19" ry="43"/><path d="M-42 0H42M-35 -24Q0 -15 35 -24M-35 24Q0 15 35 24"/>',
 'brightness-down':sun(false),'brightness-up':sun(true),
 mission:'<rect x="-44" y="-36" width="88" height="72" rx="9"/><path d="M-31 -21H30V-5H-31ZM-31 8H-7V22H-31ZM7 8H30V22H7Z" fill="currentColor" stroke="none"/>',
 launchpad:fan(9,i=>'<rect width="20" height="20" rx="5" fill="currentColor" stroke="none" x="'+(-39+i%3*29)+'" y="'+(-39+Math.floor(i/3)*29)+'"/>'),
 spotlight:'<circle cx="-9" cy="-9" r="30"/><path d="M14 14L43 43"/>',
 dictation:'<rect x="-15" y="-44" width="30" height="54" rx="15"/><path d="M-31 -4A31 31 0 0 0 31 -4M0 27V44M-14 44H14"/>',
 focus:'M16 -42C-10 1 11 33 44 26C16 59 -38 42 -39 3Q-38 -37 16 -42Z',
 'keyboard-down':'M-46 24H46M-21 8A21 21 0 0 1 21 8M0 -26V-30',
 'keyboard-up':'M-46 24H46M-21 8A21 21 0 0 1 21 8M0 -26V-36M-24 -16L-32 -24M24 -16L32 -24M-33 6H-43M33 6H43',
 previous:'<path d="M-42 0L0 -30V30ZM0 0L42 -30V30Z" fill="currentColor"/>',
 next:'<path d="M42 0L0 -30V30ZM0 0L-42 -30V30Z" fill="currentColor"/>',
 play:'<path d="M-40 -32L6 0L-40 32Z" fill="currentColor"/><path d="M23 -31V31M43 -31V31" stroke-width="11"/>',
 eject:'<path d="M-40 10L0 -32L40 10ZM-40 27H40V32H-40Z" fill="currentColor"/>',
 power:'M0 -44V0M-22 -29A39 39 0 1 0 22 -29',
 lock:'<rect x="-34" y="-7" width="68" height="49" rx="10"/><path d="M-21 -7V-24A21 21 0 0 1 21 -24V-7M0 12V23"/>',
 touch:'M-39 -16C-18 -60 44 -47 42 1M-40 12C-40 -34 30 -43 29 5L32 23M-30 28C-24 14 -33 -12 -5 -14C22 -17 12 19 22 35M-18 38C-8 14 -21 0 -1 0C9 0 -3 17 10 40M-5 44L-1 22',
 sleep:'M-41 -7H3L-41 37H3M10 -38H41L10 -9H41',
 'show-desktop':'<rect x="-44" y="-34" width="88" height="59" rx="6"/><path d="M0 27V39M-20 39H20"/>',
 screenshot:'<path d="M-45 -23V-40H-23M23 -40H45V-23M45 23V40H23M-23 40H-45V23"/><circle r="18"/>',
 emoji:'<circle r="42"/><path d="M-14 -12V-6M14 -12V-6M-20 11Q0 34 20 11"/>'
}
for(const [i,id] of ['mute','volume-down','volume-up'].entries()){
 icons[id]='<path d="M-42 -14H-25L-3 -34V34L-25 14H-42Z" fill="currentColor"/><path d="'+(!i?'M14 -12L40 12M14 12L40 -12':'M12 -14Q23 0 12 14'+(i===2?'M24 -25Q44 0 24 25M36 -35Q62 0 36 35':''))+'"/>'
}
function pictogram(id,color){
 const d=icons[id]
 if(!d)throw Error(id)
 const shape=d.startsWith('<')?d:'<path d="'+d+'"/>'
 return '<g fill="none" stroke="'+color+'" stroke-width="'+(id==='touch'?5:7)+'" stroke-linecap="round" stroke-linejoin="round">'+shape.replaceAll('currentColor',color)+'</g>'
}
module.exports={letters,pictogram}
