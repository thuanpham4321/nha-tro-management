// Identify the existing room tile layers in the checked-in scene for data binding.
const fs = require('node:fs');
const {gunzipSync} = require('node:zlib');
const scenes = JSON.parse(gunzipSync(fs.readFileSync('apps/web/public/figma/scenes.json.gz')));
function bounds(item) {
  const m=item.m, points=[];
  const add=(x,y)=>points.push([m[0]*x+m[2]*y+m[4],m[1]*x+m[3]*y+m[5]]);
  if(item.type==='path') for(const [, ...values] of item.d ?? []) {
    for(let i=0;i+1<values.length;i+=2) add(values[i],values[i+1]);
  } else if(item.w && item.h) {
    add(0,0);add(item.w,0);add(0,item.h);add(item.w,item.h);
  }
  return points.length ? [Math.min(...points.map(p=>p[0])),Math.min(...points.map(p=>p[1])),
    Math.max(...points.map(p=>p[0])),Math.max(...points.map(p=>p[1]))] : null;
}
const result={};
for(const name of ['W05','A04']) {
  const scene=scenes[name];
  const slots=scene.hits.filter(h=>/^[A-H]\d{3}$/.test(h.value)).map(hit=>{
    const [x,y]=hit.m.slice(4), {w,h}=hit;
    const indices=scene.items.flatMap((item,i)=>{
      const b=bounds(item);
      return b && b[0]>=x-3 && b[1]>=y-3 && b[2]<=x+w+3 && b[3]<=y+h+3 ? [i] : [];
    });
    const label=indices.map(i=>scene.items[i]).find(i=>i.text===hit.value);
    if(!label) throw Error('Missing code '+hit.value);
    return {code:hit.value,x,y,w,h,indices,codeLabel:{x:label.m[4]-x,y:label.m[5]-y,size:Math.abs(label.m[0]),color:label.color}};
  });
  const template=code=>slots.find(s=>s.code===code);
  const labelSlot=template(name==='W05'?'A011':'A064');
  const status=labelSlot.indices.map(i=>scene.items[i]).find(i=>i.text && i.text!==labelSlot.code);
  const overviewBox=name==='W05'?{x:352,y:604,w:1054,h:43}:{x:16,y:486,w:361,h:39};
  const overviewIndices=scene.items.flatMap((item,i)=>{
    const b=bounds(item),{x,y,w,h}=overviewBox;
    return b && b[0]>=x-3 && b[1]>=y-3 && b[2]<=x+w+3 && b[3]<=y+h+3 ? [i] : [];
  });
  const overviewCells=overviewIndices.filter(i=>{
    const b=bounds(scene.items[i]);
    return b && b[2]-b[0]<(name==='W05'?21:7.2) && b[3]-b[1]<(name==='W05'?20:19);
  });
  if(overviewCells.length!==100) throw Error(name+' expected 100 cells, got '+overviewCells.length);
  result[name]={slots,overviewBox,overviewIndices,overviewCells,templates:{
    neutral:template(name==='W05'?'A011':'A014').code,
    empty:template('A064').code,
    selected:template(name==='W05'?'A017':'A012').code
  },statusLabel:{x:status.m[4]-labelSlot.x,y:status.m[5]-labelSlot.y,size:Math.abs(status.m[0])}};
}
for(const dir of ['apps/web/public/figma','apps/mobile/assets/figma']) {
  fs.writeFileSync(dir+'/room-tiles.json',JSON.stringify(result));
}
