import { getPool, withActor } from '@algonova/kernel';
import { NextResponse, type NextRequest } from 'next/server';
import { devSkipsMfa } from '../../../../../../lib/env';
import { getCurrentCompany, getSession } from '../../../../../../lib/session';

// A brand image of the current company, read as the reader (row-level security applies).
export const dynamic = 'force-dynamic';
export const runtime = 'nodejs';

export async function GET(_request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!/^[0-9a-f-]{36}$/.test(id)) return NextResponse.json({ error: 'Not an image' }, { status: 400 });
  const session = await getSession();
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa()))
    return NextResponse.json({ error: 'Sign in first' }, { status: 401 });
  const { current } = await getCurrentCompany(session);
  if (!current) return NextResponse.json({ error: 'No company' }, { status: 403 });
  const row = await withActor(getPool(), session.actor, current.id, async (c) => {
    const r = await c.query<{ mime: string; content: Buffer }>(
      'select mime, content from reporting.brand_asset where company_id=$1 and id=$2',
      [current.id, id],
    );
    return r.rows[0] ?? null;
  });
  if (!row) return NextResponse.json({ error: 'Not found' }, { status: 404 });
  return new NextResponse(new Uint8Array(row.content), {
    headers: { 'content-type': row.mime, 'cache-control': 'private, max-age=3600' },
  });
}
