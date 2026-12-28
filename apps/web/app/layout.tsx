import type { ReactNode } from 'react';
import './style.css';
export const metadata = { title: 'Nhà trọ gia đình' };
const sections = ['Dãy phòng','Điện nước','Đối soát','Còn thiếu','Cảnh báo','Nhật ký','Báo cáo','Cài đặt'];
export default function Layout({children}:{children:ReactNode}) {
  return <html lang="vi"><body><div className="shell">
    <aside className="sidebar"><a className="brand" href="/">Nhà trọ gia đình</a>
      <nav aria-label="Điều hướng chính"><a className="nav active" href="/">Khu trọ</a><a className="nav" href="/meter-photos">Đối chiếu ảnh</a><a className="nav" href="/meter-photos">Đối chiếu ảnh</a>
      {sections.map(section => <span className="nav unavailable" key={section} title="Chưa triển khai">{section}</span>)}</nav>
    </aside><div className="content">{children}</div>
  </div></body></html>;
}
