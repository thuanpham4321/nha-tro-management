const endpoint = () => (process.env.API_URL || 'http://localhost:8000/api/v1') + '/demo/meter-photos';
export async function GET(request: Request) {
  const response = await fetch(endpoint() + new URL(request.url).search, {cache:'no-store'});
  return new Response(await response.text(), {status:response.status, headers:{'content-type':'application/json'}});
}
export async function POST(request: Request) {
  const response = await fetch(endpoint(), {method:'POST', headers:{'content-type':'application/json'}, body:await request.text()});
  return new Response(await response.text(), {status:response.status, headers:{'content-type':'application/json'}});
}
