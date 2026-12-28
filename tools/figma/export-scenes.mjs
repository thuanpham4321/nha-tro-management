// Generate editable drawing primitives from the four approved Figma frames.
// Usage: node tools/figma/export-scenes.mjs /path/to/Onboarding.fig
import fs from 'node:fs';
import path from 'node:path';
import {gzipSync} from 'node:zlib';
import {parseFig, buildTree} from './fig2json.mjs';
const input=process.argv[2];
if(!input) throw Error('Provide the exported Onboarding.fig');
const fig=parseFig(fs.readFileSync(input));
const {nodes}=buildTree(fig.message);
const key=g=>g ? `${g.sessionID}:${g.localID}` : '';
const I=[1,0,0,1,0,0];
const mat=t=>t?[t.m00??1,t.m10??0,t.m01??0,t.m11??1,t.m02??0,t.m12??0]:I;
function mul(a,b){return [a[0]*b[0]+a[2]*b[1],a[1]*b[0]+a[3]*b[1],a[0]*b[2]+a[2]*b[3],a[1]*b[2]+a[3]*b[3],a[0]*b[4]+a[2]*b[5]+a[4],a[1]*b[4]+a[3]*b[5]+a[5]]}
function commands(index){
 const bytes=fig.message.blobs?.[index]?.bytes;if(!bytes)return [];
 const b=Buffer.from(bytes),out=[];let off=0;
 while(off<b.length){const op=b[off++],n=op===0?0:op===1||op===2?2:op===3?4:op===4?6:-1;
  if(n<0||off+n*4>b.length)throw Error('Invalid path opcode '+op+' in '+index);
  const a=[op];for(let j=0;j<n;j++){a.push(b.readFloatLE(off));off+=4}out.push(a);
 }while(out.length && out[0][0]===0)out.shift();return out;
}
function color(p,opacity=1){if(!p?.color)return null;const c=p.color;
 return [Math.round(c.r*255),Math.round(c.g*255),Math.round(c.b*255),(c.a??1)*(p.opacity??1)*opacity];}
function radius(n){return n.cornerRadius??n.rectangleCornerRadii?.[0]??0}
const root=process.cwd(),web=path.join(root,'apps/web/public/figma'),mobile=path.join(root,'apps/mobile/assets/figma');
fs.mkdirSync(web,{recursive:true});fs.mkdirSync(mobile,{recursive:true});
const assets=new Set(),warnings=new Set();
function image(p){
 const h=p.image?.hash;if(!h)return null;
 const hash=typeof h==='string'?h:Buffer.from(h).toString('hex');
 const data=fig.zip?.get('images/'+hash);if(!data){warnings.add('Missing image '+hash);return null}
 const ext=data[0]===0x89?'png':data[0]===0xff?'jpg':data.toString('ascii',0,4)==='RIFF'?'webp':null;
 if(!ext){warnings.add('Unknown image format '+hash);return null}
 const name=hash+'.'+ext;
 if(!assets.has(name)){for(const dir of [web,mobile])fs.writeFileSync(path.join(dir,name),data);assets.add(name)}
 return name;
}
const targets={'W01':'160:958','W05':'161:2237','A03':'159:531','A04':'158:552'};
const scenes={};
for(const [name,id] of Object.entries(targets)){
 const rootNode=nodes.get(id);if(!rootNode)throw Error('Missing '+id);
 const items=[],hits=[];
 function visit(entry, parent=I, clips=[], overrides=new Map(), prefix='', isRoot=false, alpha=1){
  let source=entry.node; const nodeId=key(source.guid);
  const here=isRoot?prefix:(prefix?prefix+'/'+nodeId:nodeId);
  const over=overrides.get(here);
  const n=over?{...source,...over}:source;
  if(n.visible===false||n.opacity===0)return;
  const opacity=alpha*(n.opacity??1),m=mul(parent,isRoot?I:mat(n.transform));
  const w=n.size?.x??0,h=n.size?.y??0,r=radius(n);
  const box={m,w,h,r};
  const clipNext=(isRoot||n.frameMaskDisabled===false)?[...clips,box]:clips;
  const paints=(n.fillPaints??[]).filter(p=>p.visible!==false);
  const geometry=n.fillGeometry??[];
  const base={m,clips,opacity};
  const shadow=(n.effects??[]).find(e=>e.visible!==false&&e.type==='DROP_SHADOW');
  const shadowInfo=shadow?{x:shadow.offset?.x??0,y:shadow.offset?.y??0,blur:shadow.radius??0,color:color({color:shadow.color})}:null;
  for(const p of paints){
   if(p.type==='IMAGE'){
    const asset=image(p);if(asset)items.push({...base,type:'image',asset,w,h,r,clip:{m,w,h,r},mode:p.imageScaleMode??'FILL'});
   }else if(p.type==='SOLID'){
    const c=color(p);if(!c)continue;
    if(n.type==='TEXT')continue;
    if(geometry.length)for(const g of geometry){const d=commands(g.commandsBlob);if(d.length)items.push({...base,type:'path',d,color:c,rule:g.windingRule,shadow:shadowInfo})}
    else if(w&&h)items.push({...base,type:'rect',w,h,r,color:c,shadow:shadowInfo});
   }else if(p.type?.startsWith('GRADIENT'))warnings.add('Gradient '+name+' '+n.name);
  }
  if(n.type==='TEXT'){
   const text=n.textData?.characters??n.name??'';
   const c=color(paints.find(p=>p.type==='SOLID'))??[0,0,0,1];
   const derived=n.derivedTextData;
   if(derived?.glyphs?.length){
    for(const g of derived.glyphs){
     if(g.commandsBlob==null)continue;
     const d=commands(g.commandsBlob),s=g.fontSize??n.fontSize??16;
     if(!d.length)continue;
     const gm=mul(m,[s,0,0,-s,g.position?.x??0,g.position?.y??0]);
     items.push({type:'path',m:gm,clips,opacity,d,color:c,rule:'NONZERO',text});
    }
   }else if(text)items.push({...base,type:'text',text,w,h,font:n.fontName?.family??'Be Vietnam Pro',
     fontSize:n.fontSize??16,weight:n.fontName?.style?.includes('Bold')?700:n.fontName?.style?.includes('Medium')?500:400,
     color:c,align:n.textAlignHorizontal??'LEFT',lineHeight:n.lineHeight?.value??0});
  }
  if(n.type!=='TEXT'&&(n.strokePaints??[]).some(p=>p.visible!==false)){
   const c=color(n.strokePaints.find(p=>p.visible!==false));
   if(c)for(const g of n.strokeGeometry??[]){const d=commands(g.commandsBlob);if(d.length)items.push({...base,type:'path',d,color:c,rule:g.windingRule})}
  }
  const hit=n.name?.match(/^Nhãn dãy ([A-H])$/)||n.name?.match(/^Phòng ([A-H]\d{3})$/);
  if(hit&&w&&h&&n.type!=='VECTOR')hits.push({label:n.name,value:hit[1],m,w,h});
  if(name==='A04' && n.name==='Quay lại' && n.type==='FRAME' && w && h)
    hits.push({label:'Quay lại',value:'back',m,w,h});
  if(name==='W05' && n.type==='TEXT' && n.textData?.characters==='Khu trọ' && w && h)
    hits.push({label:'Khu trọ',value:'back',m,w,h});
  let children=entry.children, nextOverrides=overrides, childPrefix=here;
  if(n.type==='INSTANCE'){
   const symId=key(n.symbolData?.symbolID),sym=nodes.get(symId);
   if(!sym){warnings.add('Missing symbol '+symId);return}
   children=sym.children;
   nextOverrides=new Map(overrides);
   for(const o of [...(n.symbolData?.symbolOverrides??[]),...(n.derivedSymbolData??[])]){
    const p=(o.guidPath?.guids??[]).map(key).join('/');if(!p)continue;
    const target=here?here+'/'+p:p;
    const prev=nextOverrides.get(target)??{};
    const {guidPath,overriddenSymbolID,...rest}=o;
    if(overriddenSymbolID)rest.symbolData={symbolID:overriddenSymbolID};
    nextOverrides.set(target,{...prev,...rest});
   }
  }
  for(const child of children)visit(child,m,clipNext,nextOverrides,childPrefix,false,opacity);
 }
 visit(rootNode,I,[],new Map(),'',true);
 scenes[name]={width:rootNode.node.size.x,height:rootNode.node.size.y,items,hits};
 console.log(name,items.length,'primitives',hits.map(h=>h.value).join(','));
}
for(const dir of [web,mobile])fs.writeFileSync(path.join(dir,'scenes.json.gz'),gzipSync(JSON.stringify(scenes),{level:9}));
console.log('Assets',assets.size,'Warnings', [...warnings]);
