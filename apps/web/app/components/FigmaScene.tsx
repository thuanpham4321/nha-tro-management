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
export type RowSummary = {code:string; name:string; room_count:number;
  occupancy_counts:{OCCUPIED:number; EMPTY:number; RESERVED:number}; available_count:number};
export function inventoryHeadline(rows:RowSummary[]) {
  const occupied=rows.reduce((n,r)=>n+r.occupancy_counts.OCCUPIED,0);
  const empty=rows.reduce((n,r)=>n+r.occupancy_counts.EMPTY,0);
  return `${rows.length} dãy, ${occupied} phòng có người, ${empty} phòng trống`;
}
const headlineTemplate = '8 dãy, 752 phòng có người, 48 phòng trống';
export type RoomData = {id:number;code:string;row:string;occupancy:'EMPTY'|'RESERVED'|'OCCUPIED';availability:'READY'|'REPAIR'|'INACTIVE';version:number};
type Tile = {code:string;x:number;y:number;w:number;h:number;indices:number[];codeLabel:{x:number;y:number;size:number;color:number[]}};
type TileMap = {slots:Tile[];overviewIndices:number[];overviewCells:number[];templates:{neutral:string;empty:string;selected:string};statusLabel:{x:number;y:number;size:number}};
const tileMaps = JSON.parse(readFileSync(join(process.cwd(),'public/figma/room-tiles.json'),'utf8')) as Record<'W05'|'A04',TileMap>;
export function roomDescription(room:RoomData) {
  const occupancy={EMPTY:'Trống',RESERVED:'Đã giữ',OCCUPIED:'Có người'}[room.occupancy];
  const availability={READY:'Sẵn sàng',REPAIR:'Đang sửa',INACTIVE:'Ngừng dùng'}[room.availability];
  return `${occupancy} · ${availability}`;
}
export function roomStatus(room:RoomData) {
  if(room.availability==='REPAIR') return 'Đang sửa';
  if(room.availability==='INACTIVE') return 'Ngừng dùng';
  return room.occupancy==='EMPTY'?'Trống':room.occupancy==='RESERVED'?'Đã giữ':'Có người';
}
export type SceneName = 'W01'|'W05'|'A03'|'A04';
const data = JSON.parse(gunzipSync(readFileSync(join(process.cwd(),'public/figma/scenes.json.gz'))).toString('utf8')) as Record<SceneName,Scene>;
const matrix = (m:Matrix) => 'matrix('+m.join(' ')+')';
const color = (c?:number[]) => c ? '#'+c.slice(0,3).map(n=>Math.round(n).toString(16).padStart(2,'0')).join('') : 'none';
const path = (commands:number[][] = []) => commands.map(([op,...v]) =>
  op === 0 ? 'Z' : ['','M','L','Q','C'][op]+v.map(n=>Number(n.toFixed(4))).join(' ')).join(' ');

export function FigmaScene({name, hrefFor, rows, roomData, overviewHref}: {name:SceneName; hrefFor:(value:string)=>string|undefined; rows?:RowSummary[];
  overviewHref?:(code:string,index:number)=>string;
  roomData?:{rooms:RoomData[]; overview:RoomData[]; selected?:string; row:string}}) {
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
      {(() => {
        const tiles = roomData && (name==='W05'||name==='A04') ? tileMaps[name] : undefined;
        const removed = new Set([...(tiles?.slots.flatMap(t=>t.indices) ?? []),...(tiles?.overviewIndices ?? [])]);
        const replacements:Record<string,string> = name==='W05' && roomData ? {
          'Dãy A':`Dãy ${roomData.row}`,
          'Đang xem phòng trống, bấm phòng để nhận khách':'Chọn phòng để xem trạng thái',
          'Cả dãy A, 100 phòng':`${roomData.overview.length} phòng phù hợp`,
          'Kéo khung để xem đoạn khác':'Chọn ô để xem phòng',
          'Tìm phòng, tên, số điện thoại':'Tìm mã phòng','Đã lưu lên hệ thống':'Dữ liệu demo','6 cảnh báo':'Cảnh báo',
          'Nhận khách vào A017':roomData.selected ? `Phòng ${roomData.selected}` : 'Chưa chọn phòng',
          'Nguyễn Hữu Tài':'Chưa có hồ sơ thuê','0900 000 117':'—','1.500.000 đ':'—',
          '1.204':'—','88':'—','Giữ phòng, vào ở sau':'Chưa mở giữ phòng','Nhận khách':'Chưa mở nhận khách',
          '48 phòng trống trong khu':`${(rows ?? []).reduce((n,r)=>n+r.occupancy_counts.EMPTY,0)} phòng trống trong khu`,
        } : {};
        const replaced = new Set<string>();
        const renderItem = (it:Item,i:number) => {
          if (name === 'W01' && rows && it.text === headlineTemplate) return null;
          if (it.text && Object.hasOwn(replacements,it.text)) {
            if(replaced.has(it.text)) return null;
            replaced.add(it.text);
            return <text key={i} x={it.m[4]} y={it.m[5]} fontSize={Math.abs(it.m[0])}
              fontWeight="600" fill={color(it.color)}>{replacements[it.text]}</text>;
          }
          const fill=color(it.color);
          let element;
          if(it.type==='path') element=<path d={path(it.d)} fill={fill} fillOpacity={it.color?.[3] ?? 1} fillRule={it.rule==='ODD'?'evenodd':'nonzero'}/>;
          else if(it.type==='rect') element=<rect width={it.w} height={it.h} rx={it.r} fill={fill} fillOpacity={it.color?.[3] ?? 1}/>;
          else if(it.type==='image') element=<image href={'/figma/'+it.asset} width={it.w} height={it.h} preserveAspectRatio={it.mode==='FIT'?'xMidYMid meet':'xMidYMid slice'} clipPath={`url(#${name}-image-${i})`}/>;
          else element=<text x={0} y={it.fontSize} fontFamily={it.font} fontSize={it.fontSize} fontWeight={it.weight} fill={fill} fillOpacity={it.color?.[3] ?? 1}>{it.text}</text>;
          let result=<g transform={matrix(it.m)} opacity={it.opacity} filter={it.shadow?`url(#${name}-shadow-${i})`:undefined}>{element}</g>;
          for(const box of [...it.clips].reverse()) result=<g clipPath={`url(#${name}-clip-${clips.get(JSON.stringify(box))})`}>{result}</g>;
          return <g key={i}>{result}</g>;
        };
        return <>
          <g aria-hidden="true">{scene.items.map((it,i)=>removed.has(i) || (name==='W05' && roomData && i>=802 && i<=826) ? null:renderItem(it,i))}</g>
          {tiles && roomData && tiles.overviewCells.map((index,i)=>{
            const room=roomData.overview[i];
            if(!room) return null;
            const item=scene.items[index];
            const fill=room.code===roomData.selected ? [196,241,53,1] : [201,205,211,1];
            const art=renderItem({...item,color:fill},index);
            return overviewHref ? <a key={index} href={overviewHref(room.code,i)} aria-label={`Chọn ${room.code}`}><title>{room.code}</title>{art}</a>
              : <g key={index}>{art}</g>;
          })}
          {name==='W05' && roomData && rows && <g aria-label="Số phòng trống theo dãy">
            {rows.map((r,i)=>{
              const count=r.occupancy_counts.EMPTY, max=Math.max(1,...rows.map(x=>x.occupancy_counts.EMPTY));
              const height=count/max*190, x=798+i*76.7;
              return <g key={r.code}>
                {height>0 && <rect x={x} y={943-height} width={67} height={height} rx={6} fill={r.code===roomData.row?'#c4f135':'#c9cdd3'}/>}
                <text x={x+33.5} y={935-height} textAnchor="middle" fontSize="12" fill="#17191c">{count}</text>
                <text x={x+33.5} y={960} textAnchor="middle" fontSize="12" fill="#4e545c">{r.code}</text>
              </g>;
            })}
          </g>}
          {tiles && roomData && tiles.slots.map((slot,index)=>{
            const room=roomData.rooms[index];
            if(!room) return null;
            const kind=room.code===roomData.selected?'selected':room.occupancy==='EMPTY' && room.availability==='READY'?'empty':'neutral';
            const template=tiles.slots.find(t=>t.code===tiles.templates[kind])!;
            const dx=slot.x-template.x, dy=slot.y-template.y;
            const href=hrefFor(room.code);
            const content=<>
              <g transform={`translate(${dx} ${dy})`} aria-hidden="true">
                {template.indices.filter(i=>!scene.items[i].text).map(i=>renderItem(scene.items[i],i))}
              </g>
              <text x={slot.x+template.codeLabel.x} y={slot.y+template.codeLabel.y} fontSize={template.codeLabel.size}
                fontWeight="600" fill={color(template.codeLabel.color)}>{room.code}</text>
              <text x={slot.x+slot.w/2} y={slot.y+tiles.statusLabel.y} textAnchor="middle"
                fontSize={tiles.statusLabel.size} fill="#343a40">{roomStatus(room)}</text>
            </>;
            return href ? <a key={slot.code} href={href} aria-label={`${room.code}, ${roomStatus(room)}, ${roomDescription(room)}`} className="figma-hit">{content}</a>
              : <g key={slot.code}>{content}</g>;
          })}
        </>;
      })()}
      {name === 'W01' && rows && (() => {
        const origin=scene.items.find(it=>it.text===headlineTemplate);
        return origin && <text x={origin.m[4]} y={origin.m[5]} fontSize={Math.abs(origin.m[0])}
          fontFamily="Arial, sans-serif" fill={color(origin.color)} aria-label={inventoryHeadline(rows)}>{inventoryHeadline(rows)}</text>;
      })()}
      {scene.hits.map((hit,i)=>{if(roomData && /^[A-H]\d{3}$/.test(hit.value)) return null; const href=hrefFor(hit.value);return href && <g key={i} transform={matrix(hit.m)}><a href={href} aria-label={hit.label} className="figma-hit">
        <title>{hit.label}</title><rect width={hit.w} height={hit.h} fill="transparent"/>
      </a></g>})}
    </svg>
    <figcaption>{roomData ? 'Dữ liệu phòng từ API demo' : 'Dữ liệu minh họa từ Figma'} · {name}</figcaption>
  </figure>;
}
