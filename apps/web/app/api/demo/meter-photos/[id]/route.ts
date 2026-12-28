export async function GET(_request: Request, {params}:{params:Promise<{id:string}>}) {
  const {id} = await params;
  const base = process.env.API_URL || 'http://localhost:8000/api/v1';
  const response = await fetch(base + '/demo/meter-photos/' + encodeURIComponent(id) + '/image', {cache:'no-store'});
  return new Response(await response.arrayBuffer(), {status:response.status, headers:{'content-type':response.headers.get('content-type') || 'application/octet-stream'}});
}
