'use client';
import {useEffect, useRef, useState, type FormEvent} from 'react';
type Photo = {id:number; period:string; reading:string; captured_at:string};
export default function MeterPhotos() {
  const [room,setRoom] = useState('A012');
  const [kind,setKind] = useState('ELECTRIC');
  const [period,setPeriod] = useState('');
  const [reading,setReading] = useState('');
  const [file,setFile] = useState<File|null>(null);
  const [photos,setPhotos] = useState<Photo[]>([]);
  const [message,setMessage] = useState('');
  const [zoom,setZoom] = useState<Photo|null>(null);
  const [busy,setBusy] = useState(false);
  const [preview,setPreview] = useState('');
  const [capturedAt,setCapturedAt] = useState('');
  const [loaded,setLoaded] = useState(false);
  const fileInput = useRef<HTMLInputElement>(null);
  useEffect(() => {
    if (!file) { setPreview(''); return; }
    const url = URL.createObjectURL(file);
    setPreview(url);
    return () => URL.revokeObjectURL(url);
  }, [file]);
  async function load() {
    const response = await fetch('/api/demo/meter-photos?room_code='+encodeURIComponent(room)+'&kind='+kind+(period ? '&period='+encodeURIComponent(period) : ''));
    if (!response.ok) throw new Error('load');
    setPhotos(await response.json());
    setLoaded(true);
  }
  async function refresh() {
    setBusy(true); setMessage('');
    try { await load(); } catch { setMessage('Chưa tải được ảnh. Vui lòng thử lại.'); }
    finally { setBusy(false); }
  }
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (!file) return;
    setBusy(true); setMessage('');
    try {
      const image = await new Promise<string>((resolve,reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(String(reader.result).split(',')[1]);
        reader.onerror = reject;
        reader.readAsDataURL(file);
      });
      const response = await fetch('/api/demo/meter-photos', {method:'POST',
        headers:{'content-type':'application/json'}, body:JSON.stringify({
          room_code:room.trim().toUpperCase(), kind, period, reading, captured_at:capturedAt,
          content_type:file.type, image_base64:image
        })});
      if (!response.ok) throw new Error(response.status === 409 ? 'Ảnh kỳ này đã có.' : 'Không tải được ảnh.');
      setFile(null);
      if (fileInput.current) fileInput.current.value = '';
      try {
        await load();
        setMessage('Đã lưu ảnh.');
      } catch {
        setMessage('Đã lưu ảnh. Chưa tải được danh sách, hãy xem lại hai kỳ.');
      }
    } catch (error) {
      setMessage(error instanceof Error ? error.message+' Vui lòng kiểm tra và thử lại.' : 'Không tải được ảnh.');
    } finally { setBusy(false); }
  }
  return <main className="meter-page"><a href="/">← Khu trọ</a><h1>Đối chiếu ảnh công tơ</h1>
    <p>Dữ liệu demo</p>
    <form className="photo-form" onSubmit={submit}>
      <fieldset disabled={busy}>
      <legend>Thông tin ảnh</legend>
      <label>Mã phòng<input value={room} onChange={e=>{setRoom(e.target.value);setPhotos([]);setLoaded(false)}} required /></label>
      <label>Loại đồng hồ<select value={kind} onChange={e=>{setKind(e.target.value);setPhotos([]);setLoaded(false)}}><option value="ELECTRIC">Điện</option><option value="WATER">Nước</option></select></label>
      <label>Kỳ ghi nhận<input type="month" value={period} onChange={e=>{setPeriod(e.target.value);setPhotos([]);setLoaded(false)}} required /></label>
      <label>Chỉ số<input type="number" min="0" step="0.001" value={reading} onChange={e=>setReading(e.target.value)} required /></label>
      <label>Chọn ảnh<input ref={fileInput} type="file" accept="image/jpeg,image/png,image/webp" onChange={e=>{
        const selected = e.target.files?.[0] || null;
        setMessage('');
        if (selected && (!['image/jpeg','image/png','image/webp'].includes(selected.type) || selected.size > 10_000_000 || selected.size === 0)) {
          setFile(null); e.target.value = ''; setMessage('Chọn ảnh JPEG, PNG hoặc WebP tối đa 10 MB.');
          return;
        }
        setFile(selected); setCapturedAt(new Date().toISOString());
      }} /></label>
      {preview && <img className="photo-preview" src={preview} alt="Xem trước ảnh đã chọn" />}
      <button disabled={!file || busy}>Tải ảnh lên</button>
      <button type="button" disabled={busy} onClick={refresh}>Xem hai kỳ gần nhất</button>
    </fieldset>
    </form>
    {message && <p role="status">{message}</p>}
    {loaded && photos.length === 0 && <p>Chưa có ảnh trong khoảng kỳ đã chọn.</p>}
    <section className="grid">{photos.map((photo,index)=><article className="card" key={photo.id}>
      <strong>{period ? (photo.period === period ? 'Kỳ hiện tại' : 'Kỳ trước') : (index === 0 ? 'Kỳ gần nhất' : 'Kỳ trước')} · {photo.period}</strong>
      <button onClick={()=>setZoom(photo)}><img src={'/api/demo/meter-photos/'+photo.id} alt={'Ảnh công tơ '+photo.period} /></button>
      <span>Chỉ số {photo.reading}</span><span>{new Date(photo.captured_at).toLocaleString('vi-VN')}</span>
    </article>)}</section>
    {zoom && <dialog open className="zoom"><button onClick={()=>setZoom(null)}>Đóng ảnh</button>
      <img src={'/api/demo/meter-photos/'+zoom.id} alt={'Ảnh công tơ '+zoom.period} /></dialog>}
  </main>;
}
