import {readFileSync} from 'node:fs';
import {join} from 'node:path';
import {gunzipSync} from 'node:zlib';

type Matrix = number[];
type Box = {m:Matrix; w:number; h:number; r:number};
type Item = {type:string; m:Matrix; clips:Box[]; opacity:number; d?:number[][]; color?:number[];
  w?:number; h?:number; r?:number; asset?:string; clip?:Box; rule?:string; text?:string;
  mode?:string; font?:string; fontSize?:number; weight?:number; align?:string;
  shadow?:{x:number;y:number;blur:number;color:number[]}|null};
type Hit = {label:string;value:string;m:Matrix;w:number;h:number};
type Scene = {width:number;height:number;items:Item[];hits:Hit[]};
export type SceneName = 'W01'|'W05'|'A03'|'A04';
const data = JSON.parse(gunzipSync(readFileSync(join(process.cwd(),'public/figma/scenes.json.gz'))).toString('utf8')) as Record<SceneName,Scene>;
const matrix = (m:Matrix) => 'matrix('+m.join(' ')+')';
const color = (c?:number[]) => c ? '#'+c.slice(0,3).map(n=>Math.round(n).toString(16).padStart(2,'0')).join('') : 'none';
const path = (commands:number[][] = []) => commands.map(([op,...v]) =>
  op === 0 ? 'Z' : ['','M','L','Q','C'][op]+v.map(n=>Number(n.toFixed(4))).join(' ')).join(' ');

export function FigmaScene({name, hrefFor}: {name:SceneName; hrefFor:(value:string)=>string|undefined}) {
  const scene = data[name];
  const clips = new Map<string,number>();
  for (const item of scene.items) for (const box of item.clips) {
    const k=JSON.stringify(box); if (!clips.has(k)) clips.set(k,clips.size);
  }
  return <figure className={'figma-scene figma-'+name}>
    <svg viewBox={`0 0 ${scene.width} ${scene.height}`} role="group" aria-label={`Màn hình ${name} theo Figma, dữ liệu demo`}>
      <defs>{[...clips].map(([k,id])=>{const b=JSON.parse(k) as Box;return <clipPath key={id} id={name+'-clip-'+id} clipPathUnits="userSpaceOnUse">
        <rect transform={matrix(b.m)} width={b.w} height={b.h} rx={b.r}/>
      </clipPath>})}
      {scene.items.map((it,i)=>it.shadow && <filter key={i} id={name+'-shadow-'+i} x="-50%" y="-50%" width="200%" height="200%">
        <feDropShadow dx={it.shadow.x} dy={it.shadow.y} stdDeviation={it.shadow.blur/2} floodColor={color(it.shadow.color)} floodOpacity={it.shadow.color[3] ?? 1}/>
      </filter>)}
      {scene.items.map((it,i)=>it.type==='image' && <clipPath key={i} id={name+'-image-'+i}>
        <rect width={it.w} height={it.h} rx={it.r}/>
      </clipPath>)}</defs>
      <g aria-hidden="true">{scene.items.map((it,i)=>{
        const fill=color(it.color);
        let element;
        if(it.type==='path') element=<path d={path(it.d)} fill={fill} fillOpacity={it.color?.[3] ?? 1} fillRule={it.rule==='ODD'?'evenodd':'nonzero'}/>;
        else if(it.type==='rect') element=<rect width={it.w} height={it.h} rx={it.r} fill={fill} fillOpacity={it.color?.[3] ?? 1}/>;
        else if(it.type==='image') element=<image href={'/figma/'+it.asset} width={it.w} height={it.h} preserveAspectRatio={it.mode==='FIT'?'xMidYMid meet':'xMidYMid slice'} clipPath={`url(#${name}-image-${i})`}/>;
        else element=<text x={0} y={it.fontSize} fontFamily={it.font} fontSize={it.fontSize} fontWeight={it.weight} fill={fill} fillOpacity={it.color?.[3] ?? 1}>{it.text}</text>;
        let result=<g transform={matrix(it.m)} opacity={it.opacity} filter={it.shadow?`url(#${name}-shadow-${i})`:undefined}>{element}</g>;
        for(const box of [...it.clips].reverse()) result=<g clipPath={`url(#${name}-clip-${clips.get(JSON.stringify(box))})`}>{result}</g>;
        return <g key={i}>{result}</g>;
      })}</g>
      {scene.hits.map((hit,i)=>{const href=hrefFor(hit.value);return href && <g key={i} transform={matrix(hit.m)}><a href={href} aria-label={hit.label} className="figma-hit">
        <title>{hit.label}</title><rect width={hit.w} height={hit.h} fill="transparent"/>
      </a></g>})}
    </svg>
    <figcaption>Dữ liệu minh họa từ Figma · {name}</figcaption>
  </figure>;
}
