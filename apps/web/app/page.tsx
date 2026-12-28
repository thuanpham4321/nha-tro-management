type Row = {code:string; name:string; room_count:number};
export const dynamic = 'force-dynamic';
export default async function Home() {
  let rows:Row[] = [];
  let failed = false;
  try {
    const response = await fetch((process.env.API_URL || 'http://localhost:8000/api/v1') + '/rows', {cache:'no-store'});
    if (!response.ok) throw new Error('API');
    rows = await response.json();
  } catch { failed = true; }
  return <main><header><h1>Nhà trọ gia đình</h1><p>Khu trọ · Dãy phòng</p></header>
    {failed ? <p role="alert">Chưa kết nối được hệ thống. Vui lòng tải lại trang.</p> :
      <section className="grid" aria-label="Các dãy">{rows.map(row => <a className="card" key={row.code} href={'/rows/'+row.code}><strong>{row.name}</strong><span>{row.room_count} phòng</span></a>)}</section>}
  </main>;
}
