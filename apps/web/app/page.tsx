import {FigmaScene} from './components/FigmaScene';
export const dynamic = 'force-dynamic';
export default async function Home() {
  let codes = new Set<string>();
  try {
    const response = await fetch((process.env.API_URL || 'http://localhost:8000/api/v1') + '/rows', {cache:'no-store'});
    if (response.ok) codes = new Set((await response.json() as {code:string}[]).map(r=>r.code));
  } catch { /* Display connection state below. */ }
  if (!codes.size) return <main><p role="alert">Chưa kết nối được dữ liệu dãy phòng.</p><a href="/">Thử lại</a></main>;
  return <FigmaScene name="W01" hrefFor={value=>codes.has(value)?'/rows/'+encodeURIComponent(value):undefined}/>;
}
