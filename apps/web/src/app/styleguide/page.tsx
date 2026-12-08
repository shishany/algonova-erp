import { StyleguideShell } from './shell';
import { StyleguideSections } from './sections';

/** `/styleguide`: every token and component of the Algonova Design System, inside the placeholder shell. */
export default function StyleguidePage() {
  return (
    <StyleguideShell>
      <StyleguideSections />
    </StyleguideShell>
  );
}
