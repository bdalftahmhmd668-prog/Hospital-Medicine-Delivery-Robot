'use strict';
const $=id=>document.getElementById(id),names={pharmacy:'Pharmacy',corridor:'Main',corridor_north:'North',corridor_south:'South',corridor_east:'East',icu:'ICU',carried:'Carried'};
for(let i=1;i<=4;i++)names['patient_room_'+i]='Room '+i;
const label=x=>names[x]||x, value=x=>$(x).value;
const pos={pharmacy:[310,451],corridor:[463,485],corridor_north:[717,348],corridor_east:[1112,496],corridor_south:[743,678],patient_room_1:[650,263],patient_room_2:[1012,268],patient_room_3:[1055,879],patient_room_4:[375,878],icu:[1290,615]};
const tags={pharmacy:[191,328],corridor:[457,549],corridor_north:[650,404],corridor_east:[1112,557],corridor_south:[731,741],patient_room_1:[575,115],patient_room_2:[1003,123],patient_room_3:[1200,928],patient_room_4:[260,923],icu:[1365,395]};
const bends={
'pharmacy:corridor':[[371,457],[419,485]],
'corridor:corridor_north':[[463,351]],
'corridor:corridor_south':[[490,673]],
'corridor_north:patient_room_1':[[705,311]],
'corridor_north:patient_room_2':[[1067,346],[1060,311]],
'corridor_north:corridor_east':[[1102,350]],
'corridor_east:icu':[[1160,583],[1204,604]],
'corridor_east:patient_room_3':[[1130,655],[990,675],[983,762],[1000,836]],
'corridor_south:patient_room_3':[[990,675],[983,762],[1000,836]],
'corridor_south:patient_room_4':[[495,687],[496,885]]};
function path(a,b){let rev=bends[b+':'+a];return [pos[a],...(rev?[...rev].reverse():bends[a+':'+b]||[]),pos[b]]}
let layout=window.layout,live=false,rooms=[],links=[],blocked=[],closed=[],mode='bfs',plan=null,index=0,phase=0,playing=false,frame=0,last=0,ver=0;
const same=(a,b)=>a[0]===b[0]&&a[1]===b[1]||a[1]===b[0]&&a[0]===b[1];
function options(id,list,def){let old=value(id);$(id).replaceChildren(...list.map(k=>new Option(label(k),k)));$(id).value=list.includes(old)?old:def||list[0]}
function menus(){
 let all=layout.places.concat(rooms),rs=layout.rooms.concat(rooms);
 options('robot',all);options('dose',['pharmacy','carried',...rs]);options('target',rs);
 options('wing',all.filter(k=>k.startsWith('corridor')&&!rooms.includes(k)),'corridor_south');
 options('from',all);options('to',all,'patient_room_3');editLabels()
}
function base(){return {robot:value('robot'),dose:value('dose')}}
function state(i){return i?plan.steps[i-1]:base()}
function bot([x,y]){$('bot').setAttribute('transform','translate('+x+' '+y+') scale(1.15)')}
function routeLine(points,c,w,dash=''){return '<polyline points="'+points.map(p=>p.join(',')).join(' ')+'" fill="none" stroke="'+c+'" stroke-width="'+w+'" stroke-dasharray="'+dash+'" stroke-linecap="round" stroke-linejoin="round"/>'}
function draw(){
 let s=state(index),dest=value('target'),roads='',labels='',walls='';
 for(let [a,b] of [...layout.edges,...links]){
 let shut=closed.some(pair=>same(pair,[a,b]));
 if(shut||links.some(pair=>same(pair,[a,b])))roads+=routeLine(path(a,b),shut?'#ff4147':'#8ad9ff',7,'13 12')
 }
 if(plan)plan.steps.forEach((x,i)=>{if(x.action==='move'){
 let pts=path(state(i).robot,x.robot);
 roads+='<g style="filter:drop-shadow(0 0 13px #00ff90)">'+routeLine(pts,'#29ff9a',13)+routeLine(pts,'#c6ffe7',5)+'</g>';
 for(let j=1;j<pts.length;j++){let [a,b]=pts[j-1],[c,d]=pts[j];if(Math.hypot(c-a,d-b)>120)roads+='<path transform="translate('+(a+c)/2+' '+(b+d)/2+') rotate('+Math.atan2(d-b,c-a)*180/Math.PI+')" d="M-7 -12 L5 0 -7 12" stroke="white" fill="none" stroke-width="6"/>'}
 }});
 for(let k of [...layout.places,...rooms]){
 let [x,y]=tags[k],off=blocked.includes(k),title=label(k)+(off?' closed':''),w=Math.max(89,title.length*14+26);
 labels+='<g transform="translate('+x+' '+y+')"><rect x="'+(-w/2)+'" y="-24" width="'+w+'" height="48" rx="12" fill="'+(off?'#ac2431':k===dest?'#006455':'#081020eb')+'" stroke="'+(k===dest?'#65ffd3':'#ffffff36')+'" stroke-width="2"/><text y="8">'+title+'</text></g>';
 let [u,v]=pos[k];
 if(off)walls+='<g transform="translate('+u+' '+v+')" style="filter:drop-shadow(0 0 13px #ff2626)"><rect x="-68" y="-38" width="136" height="28" rx="5" fill="url(#stripe)" stroke="#ff5454" stroke-width="4"/><path d="M-63 -46v51m126 -51v51" stroke="#ed242c" stroke-width="9"/></g>';
 if(k===dest)labels+='<g transform="translate('+u+' '+v+')"><path d="M0 0 Q-54 -62 0 -67 Q54 -62 0 0" fill="#18d795" stroke="white" stroke-width="5"/><circle cy="-43" r="10" fill="#073f39"/></g>';
 if(s.dose===k)labels+='<g transform="translate('+(u+52)+' '+(v-18)+')"><circle r="23" fill="#fff"/><path d="M-14 0h28M0 -14v28" stroke="#079567" stroke-width="9"/></g>'
 }
 $('roads').innerHTML=roads;$('labels').innerHTML=labels;$('walls').innerHTML=walls;
 $('parcel').style.display=s.dose==='carried'?'':'none';bot(pos[s.robot])
}
function stop(){playing=false;cancelAnimationFrame(frame);$('play').textContent='▶'}
function reset(){stop();index=0;phase=0;render()}
function clearPlan(){ver++;plan=null;reset();$('note').textContent='Select Compute route to plan the delivery.'}
function render(){
 draw();let total=plan?.steps.length||0,done=plan&&index===total;
 $('status').textContent=done?'Delivered':playing?'In transit':index||phase?'Paused':plan?'Planned':'Ready';
 $('save').disabled=!done;$('play').disabled=!plan||!total;$('next').disabled=!plan||!!done;
 $('step').textContent='Step '+index+' of '+total;
 document.querySelector('progress').value=done?1:total?index/total:0;
 for(let key of ['expanded','visited'])$(key).textContent=plan?plan[key]:'–';
 $('count').textContent=plan?total:'–';
 $('log').replaceChildren(...(plan?plan.steps.slice(0,index):[]).map(x=>{let d=document.createElement('div');d.textContent=x.action==='move'?'Reached '+label(x.robot):x.action==='pick_up_medicine'?'Picked up medicine':'Delivered to '+label(x.robot);return d}));
 $('log').scrollTop=$('log').scrollHeight;
 if(plan)$('note').textContent=done?'Goal verified at '+label(value('target')):mode.toUpperCase()+' • '+total+' actions. Press play or step forward.'
}
function sample(pts,t){
 let lengths=pts.slice(1).map(([x,y],i)=>Math.hypot(x-pts[i][0],y-pts[i][1])),d=lengths.reduce((a,b)=>a+b,0)*t;
 for(let i=0;i<lengths.length;i++){if(d<=lengths[i])return pts[i].map((x,j)=>x+(pts[i+1][j]-x)*d/lengths[i]);d-=lengths[i]}
 return pts.at(-1)
}
function tick(now){
 if(!playing)return;
 phase+=Math.min(100,now-last)*Number(value('speed'))/1200;last=now;
 let x=plan.steps[index];
 if(phase>=1){index++;phase=0;if(index===plan.steps.length)stop();render()}
 else if(x.action==='move')bot(sample(path(state(index).robot,x.robot),phase));
 if(playing)frame=requestAnimationFrame(tick)
}
function play(){
 if(!plan||!plan.steps.length)return;
 if(playing){stop();$('status').textContent='Paused';return}
 if(index===plan.steps.length)reset();playing=true;last=performance.now();$('play').textContent='Ⅱ';$('status').textContent='In transit';frame=requestAnimationFrame(tick)
}
async function compute(){
 clearPlan();const id=ver;
 const d={...base(),mode,target:value('target'),rooms,links:links.filter(([a,b])=>!(a==='corridor'&&rooms.includes(b))),blocked:layout.places.filter(p=>blocked.includes(p)),closed};
 try{
 let result=live?await (await fetch('/route',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(d)})).json():samples[[mode,d.robot,d.dose,d.target,...d.blocked].join(':')];
 if(id!==ver)return;
 if(result.status==='verified'){plan=result;render()}
 else{$('status').textContent=result.status==='no_path'?'No route':'Invalid start';$('note').textContent=result.status==='no_path'?'Reopen a corridor or link and try again.':'Move the robot outside the closed corridor.';
 $('expanded').textContent=result.expanded;$('visited').textContent=result.visited}
 }catch(e){if(id===ver)$('note').textContent='Could not reach the planner. Restart MediRoute.'}
}
function editLabels(){
 let pair=[value('from'),value('to')];
 $('block').textContent=(blocked.includes(value('wing'))?'Reopen':'Close')+' corridor';
 $('link').disabled=pair[0]===pair[1];
 $('link').textContent=closed.some(x=>same(x,pair))?'Reopen link':[...layout.edges,...links].some(x=>same(x,pair))?'Close link':'Connect rooms'
}
function apply(){clearPlan();editLabels();$('modal').close()}
$('edit').onclick=()=>{if(playing)play();$('modal').showModal()};
$('close').onclick=()=>$('modal').close();
$('block').onclick=()=>{let x=value('wing');blocked=blocked.includes(x)?blocked.filter(k=>k!==x):[...blocked,x];apply()};
$('link').onclick=()=>{let p=[value('from'),value('to')];if(closed.some(x=>same(x,p)))closed=closed.filter(x=>!same(x,p));else if([...layout.edges,...links].some(x=>same(x,p)))closed.push(p);else links.push(p);apply()};
$('add').onclick=()=>{
 let r=value('name').trim().toLowerCase();
 if(!/^[a-z][a-z0-9_]{0,11}$/.test(r)||r in names||rooms.length>=5||rooms.includes(r)){$('info').textContent='Choose a unique short name like ward_5. Maximum five rooms.';return}
 let x=150+rooms.length*305;pos[r]=[x,992];tags[r]=[x,992];rooms.push(r);links.push(['corridor',r]);$('name').value='';menus();apply();
};
$('clear').onclick=()=>{rooms=[];blocked=[];closed=[];links=[];menus();apply()};
for(let k of ['robot','dose','target'])$(k).onchange=clearPlan;
for(let k of ['wing','from','to'])$(k).onchange=editLabels;
for(let k of ['bfs','dfs'])$(k).onclick=()=>{mode=k;for(let a of ['bfs','dfs'])$(a).classList.toggle('active',a===mode);clearPlan()};
$('compute').onclick=compute;$('play').onclick=play;$('reset').onclick=reset;
$('next').onclick=()=>{stop();phase=0;index++;render()};
$('theme').onclick=()=>document.body.classList.toggle('light');
$('save').onclick=()=>{
 let a=document.createElement('a');a.download='delivery_log.txt';
 a.href=URL.createObjectURL(new Blob(['MediRoute simulation\n',JSON.stringify({time:new Date().toISOString(),mode,start:base(),target:value('target'),blocked,closed,links,rooms,...plan},null,2)],{type:'text/plain'}));a.click();setTimeout(()=>URL.revokeObjectURL(a.href),3000)
};
let z=1,dx=0,dy=0,drag=null;
function zoom(){
 let v=$('viewport'),limit=(n,b)=>Math.sign(n)*Math.min(Math.abs(n),b*(z-1)/2);
 dx=limit(dx,v.clientWidth);dy=limit(dy,v.clientHeight);$('map').style.transform='translate('+dx+'px,'+dy+'px) scale('+z+')'
}
$('plus').onclick=()=>{z=Math.min(3,z+.25);zoom()};$('minus').onclick=()=>{z=Math.max(1,z-.25);zoom()};
$('viewport').onpointerdown=e=>{drag=[e.clientX-dx,e.clientY-dy];$('viewport').setPointerCapture(e.pointerId)};
$('viewport').onpointermove=e=>{if(drag){dx=e.clientX-drag[0];dy=e.clientY-drag[1];zoom()}};
$('viewport').onlostpointercapture=()=>drag=null;
(async()=>{
 if(location.protocol!=='file:'){try{let m=await(await fetch('/map')).json();if(m.rooms){layout=m;live=true}}catch{}}
 $('system').textContent=live?'Prolog online':'Offline demo';
 $('custom').hidden=!live;$('info').textContent=live?'Custom links are shown as direct shortcuts.':'Open Start_MediRoute.cmd to add rooms and custom links.';
 menus();await compute()
})();
