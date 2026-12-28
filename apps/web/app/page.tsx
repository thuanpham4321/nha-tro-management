import {FigmaScene, type RowSummary} from './components/FigmaScene';
export const dynamic = 'force-dynamic';
export default async function Home() {
  let rows:RowSummary[] | null = null;
  try {
    const response = await fetch((process.env.API_URL || 'http://localhost:8000/api/v1') + '/rows', {cache:'no-store'});
    if (response.ok) rows = await response.json() as RowSummary[];
  } catch { /* Display connection state below. */ }
  if (rows === null) return <main><p role="alert">Chưa kết nối được dữ liệu dãy phòng.</p><a href="/">Thử lại</a></main>;
  if (!rows.length) return <main><p>Chưa có dãy phòng.</p><a href="/">Tải lại</a></main>;
  const codes = new Set(rows.map(row=>row.code));
  return <FigmaScene name="W01" rows={rows} hrefFor={value=>codes.has(value)?'/rows/'+encodeURIComponent(value):undefined}/>;
}
