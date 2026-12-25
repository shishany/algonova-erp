import { financeDocuments } from '@algonova/finance';
import { getPool, withActor } from '@algonova/kernel';
import {
  compile,
  diffImages,
  fromModel,
  loadBrandImages,
  renderPng,
  resolveBrand,
  type Brand,
  type Template,
} from '@algonova/reporting';
import { NextResponse, type NextRequest } from 'next/server';
import { devSkipsMfa } from '../../../../../../lib/env';
import { templateForPreview } from '../../../../../../lib/reporting';
import { getCurrentCompany, getSession } from '../../../../../../lib/session';

// A page image of a company template drawn from the document type's sample data: the designer's preview (§4.3 step 2),
// and the old page, the new page or the red-marked difference of the two for the approver (§4.3 step 4). Nothing is stored.
// `v` is a version id (default: the newest); `against` is the version id to compare with, or `delivered` for the
// delivered original the template was copied from. `mode` is page, old or diff.
export const dynamic = 'force-dynamic';
export const runtime = 'nodejs';

const fail = (status: number, message: string) => NextResponse.json({ error: message }, { status });
const uuid = /^[0-9a-f-]{36}$/;

export async function GET(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!uuid.test(id)) return fail(400, 'Not a template');
  const session = await getSession();
  if (!session || (session.aal !== 'aal2' && !devSkipsMfa())) return fail(401, 'Sign in first');
  const { current } = await getCurrentCompany(session);
  if (!current) return fail(403, 'No company');
  const q = request.nextUrl.searchParams;
  const lang = q.get('lang') === 'ar' ? 'ar' : q.get('lang') === 'both' ? 'both' : 'en';
  const mode = q.get('mode') === 'diff' ? 'diff' : q.get('mode') === 'old' ? 'old' : 'page';
  const v = q.get('v');
  const against = q.get('against');
  if ((v && !uuid.test(v)) || (against && against !== 'delivered' && !uuid.test(against)))
    return fail(400, 'Bad version');

  const head = await templateForPreview(session.actor, current.id, id, v);
  if (!head) return fail(404, 'Template not found');
  const type = financeDocuments.get(head.documentType);
  if (!type?.sample) return fail(422, 'There is no sample data for this document type');

  const draw = async (template: Template, brand: Brand | null) => {
    const images = await withActor(getPool(), session.actor, current.id, (c) =>
      loadBrandImages(c, current.id, brand),
    );
    const { html } = compile(template, type.sample, {
      language: lang,
      digits: 'western',
      bilingualDirection: 'rtl',
      brand,
      brandImages: images,
    });
    return renderPng(html, template.page.marginMm);
  };
  // A draft previews with the profile as it is now; a submitted or published version with the profile it carries.
  const brandFor = async (stored: Brand | null, profileId: string | null) =>
    stored ??
    (await withActor(getPool(), session.actor, current.id, (c) => resolveBrand(c, current.id, profileId)));

  try {
    const newer = await draw(head.template, await brandFor(head.brand, head.brandId));
    let png = newer;
    if (mode !== 'page') {
      let base: { template: Template; brand: Brand | null } | null = null;
      if (against && against !== 'delivered') {
        const o = await templateForPreview(session.actor, current.id, id, against);
        if (o) base = { template: o.template, brand: await brandFor(o.brand, o.brandId) };
      } else {
        const from = await withActor(getPool(), session.actor, current.id, async (c) => {
          const r = await c.query<{ copied_from: string | null }>(
            'select copied_from from reporting.print_template where company_id=$1 and id=$2',
            [current.id, id],
          );
          return r.rows[0]?.copied_from ?? null;
        });
        const key = from?.split('@')[0];
        const t = key ? [type.template, ...(type.history ?? [])].find((x) => x.key === key) : undefined;
        if (t)
          base = { template: fromModel('x', 1, { ...t, key: undefined, version: undefined }), brand: null };
      }
      if (!base) return fail(404, 'There is nothing to compare with');
      const older = await draw(base.template, base.brand);
      png = mode === 'old' ? older : diffImages(older, newer).png;
    }
    return new NextResponse(new Uint8Array(png), {
      headers: { 'content-type': 'image/png', 'cache-control': 'private, no-store' },
    });
  } catch (e) {
    return fail(500, (e as Error).message);
  }
}
