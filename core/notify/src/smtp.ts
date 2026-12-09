import { createConnection } from 'node:net';

/** A minimal SMTP sender for the local mail catcher (Mailpit on the local Supabase stack). No credentials, plain text. */
export function smtpAdapter(host: string, port: number) {
  return (m: { to: string; subject: string; body: string; from: string }): Promise<{ providerId: string }> =>
    new Promise((resolve, reject) => {
      const socket = createConnection({ host, port });
      const id = `${Date.now().toString(36)}@algonova.local`;
      const script = [
        `HELO algonova.local`,
        `MAIL FROM:<${m.from}>`,
        `RCPT TO:<${m.to}>`,
        `DATA`,
        `From: ${m.from}\r\nTo: ${m.to}\r\nSubject: =?UTF-8?B?${Buffer.from(m.subject).toString('base64')}?=\r\nMessage-ID: <${id}>\r\nContent-Type: text/plain; charset=UTF-8\r\n\r\n${m.body.replace(/^\./gm, '..')}\r\n.`,
        `QUIT`,
      ];
      let step = -1;
      let buf = '';
      socket.setTimeout(5000, () => {
        socket.destroy();
        reject(new Error('The mail catcher did not answer'));
      });
      socket.on('error', (e) => reject(e));
      socket.on('data', (d) => {
        buf += d.toString();
        if (!buf.endsWith('\r\n')) return;
        const code = Number(buf.slice(0, 3));
        buf = '';
        if (code >= 400) {
          socket.destroy();
          return reject(new Error(`SMTP ${code}`));
        }
        step += 1;
        const next = script[step];
        if (next === undefined) return;
        socket.write(`${next}\r\n`);
        if (step === script.length - 1) {
          socket.end();
          resolve({ providerId: id });
        }
      });
    });
}
