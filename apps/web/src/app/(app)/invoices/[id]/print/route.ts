import { executeCommand, getPool, withActor } from '@algonova/kernel';
import { printFinanceDocument } from '@algonova/finance';
import { readStoredFile } from '@algonova/reporting';
import { NextResponse, type NextRequest } from 'next/server';
import { devSkipsMfa } from '../../../../../lib/env';
import { getCurrentCompany, getSession } from '../../../../../lib/session';

// Print an invoice or credit note: the one print path (report-designer.md §6 rule 2). The command decides original,
// copy or draft, stores the PDF and writes the print log; this route only hands the stored file back. Every request is a
// new print on purpose: pressing Print twice makes copy 1, which is what the print log is for.
export const dynamic = 'force-dynamic';
export const runtime = 'nodejs';

const fail = (status: number, message: string) => NextResponse.json({ error: message }, { status });

export async function GET(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!/^[0-9a-f-]{36}$/.test(id)) return fail(400, 'Not an invoice');
  const session = await getSession();
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return fail(401, 'Sign in first');
  const { current } = await getCurrentCompany(session);
  if (!current) return fail(403, 'No company');
  const lang = request.nextUrl.searchParams.get('lang');
  const language = lang === 'en' || lang === 'ar' ? lang : 'both';

  const kind = await withActor(getPool(), session.actor, current.id, async (c) => {
    const r = await c.query<{ kind: string }>('select kind from ar.invoice where company_id=$1 and id=$2', [
      current.id,
      id,
    ]);
    return r.rows[0]?.kind ?? null;
  });
  if (!kind) return fail(404, 'Invoice not found');
  if (kind !== 'invoice' && kind !== 'credit_note')
    return fail(422, 'There is no print template for this kind of document yet');

  const result = await executeCommand(getPool(), printFinanceDocument, {
    actor: session.actor,
    companyId: current.id,
    input: { documentType: kind, recordId: id, language },
    idempotencyKey: crypto.randomUUID(),
    channel: 'web',
  });
  if (!result.ok)
    return fail(result.code === 'forbidden' ? 403 : result.code === 'validation' ? 422 : 500, result.message);
  const file = await readStoredFile(getPool(), session.actor, current.id, result.data.fileId);
  if (!file) return fail(404, 'The stored document is not readable');
  return new NextResponse(new Uint8Array(file.content), {
    headers: {
      'content-type': file.mime,
      'content-disposition': `inline; filename="${file.name}"`,
      'cache-control': 'private, no-store',
    },
  });
}
