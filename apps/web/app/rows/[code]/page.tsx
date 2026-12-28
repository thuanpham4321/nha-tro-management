import {redirect, notFound} from 'next/navigation';
import {FigmaScene, roomDescription, type RoomData, type RowSummary} from '../../components/FigmaScene';
export const dynamic = 'force-dynamic';
type Params = Record<string,string|undefined>;
const occupancies=['EMPTY','RESERVED','OCCUPIED'];
const availabilities=['READY','REPAIR','INACTIVE'];
export default async function RowPage({params,searchParams}:{params:Promise<{code:string}>;searchParams:Promise<Params>}) {
  const code=(await params).code.toUpperCase(), query=await searchParams;
  const row=(query.row || code).toUpperCase();
  const q=(query.q || '').trim().slice(0,80);
  const occupancy=occupancies.includes(query.occupancy || '') ? query.occupancy : '';
  const availability=availabilities.includes(query.availability || '') ? query.availability : '';
  const page=Math.max(1,Math.min(1000, Number.parseInt(query.page || '1',10)||1));
  const makeUrl=(changes:Params={})=>{
    const values:Params={q,occupancy,availability,page:String(page),selected:query.selected,...changes};
    const search=new URLSearchParams();
    for(const [key,value] of Object.entries(values)) if(value) search.set(key,value);
    return '/rows/'+encodeURIComponent(changes.row || row)+'?'+search.toString();
  };
  if(row!==code) redirect(makeUrl({row,page:'1',selected:undefined}));
  const base=process.env.API_URL || 'http://localhost:8000/api/v1';
  const rowResponse=await fetch(base+'/rows',{cache:'no-store'}).catch(()=>null);
  if(rowResponse?.ok) {
    const rows=await rowResponse.json() as RowSummary[];
    if(!rows.some(r=>r.code===row)) notFound();
    const filters=new URLSearchParams({row,page:'1',page_size:'100'});
    if(q) filters.set('q',q);
    if(occupancy) filters.set('occupancy',occupancy);
    if(availability) filters.set('availability',availability);
    const response=await fetch(base+'/rooms?'+filters,{cache:'no-store'}).catch(()=>null);
    if(response?.ok) {
      const data=await response.json() as {items:RoomData[];total:number};
      const allRooms=[...data.items];
      for(let p=2;allRooms.length<data.total;p++) {
        filters.set('page',String(p));
        const more=await fetch(base+'/rooms?'+filters,{cache:'no-store'}).catch(()=>null);
        if(!more?.ok) return <main><p role="alert">Chưa tải đủ dữ liệu phòng.</p><a href={makeUrl()}>Thử lại</a></main>;
        const batch=(await more.json() as {items:RoomData[]}).items;
        if(!batch.length) break;
        allRooms.push(...batch);
      }
      const schematic=allRooms.length===100 && !q && !occupancy && !availability;
      const start=(page-1)*10;
      const visible=schematic ? [...allRooms.slice(start,start+10),...allRooms.slice(50+start,60+start)]
        : allRooms.slice((page-1)*20,page*20);
      const selected=visible.find(r=>r.code===query.selected)?.code || visible[0]?.code;
      return <>
        <form className="inventory-tools" action={'/rows/'+encodeURIComponent(row)} method="get">
          <label>Dãy phòng<select name="row" defaultValue={row}>{rows.map(r=><option key={r.code} value={r.code}>{r.name}</option>)}</select></label>
          <label>Tìm mã phòng<input name="q" defaultValue={q} placeholder="Ví dụ A012"/></label>
          <label>Trạng thái thuê<select name="occupancy" defaultValue={occupancy || ''}>
            <option value="">Tất cả</option><option value="EMPTY">Trống</option><option value="RESERVED">Đã giữ</option><option value="OCCUPIED">Có người</option>
          </select></label>
          <label>Khả dụng<select name="availability" defaultValue={availability || ''}>
            <option value="">Tất cả</option><option value="READY">Sẵn sàng</option><option value="REPAIR">Đang sửa</option><option value="INACTIVE">Ngừng dùng</option>
          </select></label>
          <button type="submit">Lọc phòng</button>
          <a href={'/rows/'+encodeURIComponent(row)}>Xóa bộ lọc</a>
        </form>
        {visible.length ? <FigmaScene name="W05" rows={rows} roomData={{rooms:visible,overview:allRooms,selected,row}}
          overviewHref={(value,index)=>makeUrl({selected:value,page:String((schematic ? Math.floor((index%50)/10) : Math.floor(index/20))+1)})}
          hrefFor={value=>value==='back'?'/':allRooms.some(r=>r.code===value)?makeUrl({selected:value}):undefined}/>
          : <main><p role="status">Không tìm thấy phòng phù hợp.</p><a href={makeUrl({q:'',occupancy:'',availability:'',page:'1'})}>Xóa bộ lọc</a></main>}
        <nav className="inventory-pages" aria-label="Trang phòng">
          {page>1 && <a href={makeUrl({page:String(page-1),selected:undefined})}>Trang trước</a>}
          <span>Trang {page} · {data.total} phòng</span>
          {selected && <span role="status">{selected} · {roomDescription(visible.find(r=>r.code===selected)!)}</span>}
          {page*20<data.total && <a href={makeUrl({page:String(page+1),selected:undefined})}>Trang sau</a>}
        </nav>
      </>;
    }
  }
  return <main><p role="alert">Chưa kết nối được dữ liệu phòng.</p><a href={makeUrl()}>Thử lại</a></main>;
}
