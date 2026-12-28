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
  const total = rows.reduce((sum, row) => sum + row.room_count, 0);
  return <main><header><p className="eyebrow">Web quản lý</p><h1>Khu trọ</h1>
    <p>{failed ? 'Chưa kết nối dữ liệu' : `${rows.length} dãy · ${total} phòng`}</p></header>
    {failed ? <p role="alert" className="notice">Chưa kết nối được hệ thống. Vui lòng tải lại trang.</p> :
      <section aria-label="Chọn dãy phòng"><h2>Chọn dãy</h2>
      {rows.length === 0 && <p>Chưa có dãy phòng.</p>}
      <div className="grid">{rows.map((row, index) => <a className={'card row-card'+(index === 0 ? ' first' : '')} key={row.code} href={'/rows/'+encodeURIComponent(row.code)}>
        <strong>{row.name}</strong><span>{row.room_count} phòng</span><span className="open">Mở dãy {row.code} →</span>
      </a>)}</div></section>}
  </main>;
}
