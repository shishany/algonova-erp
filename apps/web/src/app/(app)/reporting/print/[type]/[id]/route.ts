import { executeCommand, getPool } from '@algonova/kernel';
import { printFinanceDocument } from '@algonova/finance';
import { readStoredFile } from '@algonova/reporting';
import { NextResponse, type NextRequest } from 'next/server';
import { devSkipsMfa } from '../../../../../../lib/env';
import { getCurrentCompany, getSession } from '../../../../../../lib/session';

// Print a finance document that has no page of its own yet (today: the payment voucher), through the one print path
// (report-designer.md §6 rule 2). The command decides original, copy or draft and writes the print log; this route only
// hands the stored file back. Each request is a new print on purpose, like the invoice route.
export const dynamic = 'force-dynamic';
export const runtime = 'nodejs';

const TYPES = new Set(['payment_voucher']);
const fail = (status: number, message: string) => NextResponse.json({ error: message }, { status });

export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ type: string; id: string }> },
) {
  const { type, id } = await params;
  if (!TYPES.has(type)) return fail(404, 'Unknown document type');
  if (!/^[0-9a-f-]{36}$/.test(id)) return fail(400, 'Not a document');
  const session = await getSession();
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return fail(401, 'Sign in first');
  const { current } = await getCurrentCompany(session);
  if (!current) return fail(403, 'No company');
  const lang = request.nextUrl.searchParams.get('lang');
  const language = lang === 'en' || lang === 'ar' ? lang : 'both';

  const result = await executeCommand(getPool(), printFinanceDocument, {
    actor: session.actor,
    companyId: current.id,
    input: { documentType: type, recordId: id, language },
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
