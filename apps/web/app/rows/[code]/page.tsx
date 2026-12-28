export const dynamic = 'force-dynamic';
type Room = {code:string; occupancy:string; availability:string};
export default async function RowPage({params}:{params:Promise<{code:string}>}) {
  const {code} = await params;
  let rooms:Room[] = [];
  let failed = false;
  try {
    const response = await fetch((process.env.API_URL || 'http://localhost:8000/api/v1') + '/rooms?row='+encodeURIComponent(code)+'&page_size=100', {cache:'no-store'});
    if (!response.ok) throw new Error('API');
    rooms = (await response.json()).items;
  } catch { failed = true; }
  return <main><a href="/">← Khu trọ</a><h1>Dãy {code}</h1>
    {failed ? <p role="alert">Chưa kết nối được hệ thống.</p> : <section className="grid">{rooms.map(room=><article className="card" key={room.code}><strong>{room.code}</strong><span>{room.occupancy === 'EMPTY' ? 'Trống' : room.occupancy}</span></article>)}</section>}
  </main>;
}
