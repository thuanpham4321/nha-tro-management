import {FigmaScene} from '../../components/FigmaScene';
export const dynamic = 'force-dynamic';
export default async function RowPage({params}:{params:Promise<{code:string}>}) {
  const {code} = await params;
  const response = await fetch((process.env.API_URL || 'http://localhost:8000/api/v1') + '/rooms?row='+encodeURIComponent(code)+'&page_size=100', {cache:'no-store'}).catch(()=>null);
  if (code.toUpperCase() === 'A' && response?.ok) return <FigmaScene name="W05" hrefFor={value=>value==='back'?'/':undefined}/>;
  const rooms = response?.ok ? (await response.json()).items as {code:string;occupancy:string;availability:string}[] : [];
  return <main><a href="/">← Khu trọ</a><h1>Dãy {code}</h1>
    {!response?.ok ? <p role="alert">Chưa kết nối được hệ thống.</p> : <section className="grid">
      {rooms.map(room=><article className="card" key={room.code}><strong>{room.code}</strong><span>{room.occupancy === 'EMPTY' ? 'Trống' : room.occupancy}</span></article>)}
    </section>}
  </main>;
}
