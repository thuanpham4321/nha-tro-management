import {notFound} from 'next/navigation';
import {FigmaScene, type SceneName} from '../../components/FigmaScene';
export default async function DesignPreview({params}:{params:Promise<{name:string}>}) {
  const {name} = await params;
  if (!['W01','W05','A03','A04'].includes(name)) notFound();
  return <FigmaScene name={name as SceneName} hrefFor={()=>undefined}/>;
}
