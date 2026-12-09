# Notifications — الإشعارات

| | |
| --- | --- |
| **Layer** | Core service (`core/notify` defines, `apps/worker` delivers; `notify` schema) |
| **Phase** | 03 (Engine): in-app, email, push, rules, digest, reminders; SMS and WhatsApp when the owner approves a provider (§11) |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0006) |
| **Replaces in architecture** | The notify row of §4 and the "notifications per step" point of §6 point here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted (ADR-0006) |

## 1. Purpose and scope

One service tells people what they need to know, once, in their language, on the channel they prefer. Modules never send email or messages themselves: they publish events, and notification rules decide who hears about them, when and how.

**In scope**
- **Rules:** on an event, on a schedule, or relative to a date on a record (reminders).
- **Recipients:** resolved from the record, roles, followers and organisation, never from free queries.
- **Templates:** in Arabic and English, with fields from the record and an optional attached document.
- **Channels:** in-app (the bell), email, push to the mobile app and the browser, SMS and WhatsApp.
- **Daily digest:** one message per person per morning with everything due.
- **Preferences** per person, **quiet hours**, **deduplication**, the delivery queue, retries and the delivery monitor.
- **One-tap links** for approvals (workflow decision 1), signed and single-use.

**Out of scope**
- What an approval step does: the workflow engine. Its notification and SLA steps call this service.
- KPI alerts and their rules: the reporting and KPI service. It hands each fired alert to this service for delivery.
- Marketing campaigns to customers: the marketing module (phase 09), which uses the same channels with consent rules of its own.
- Print layouts: the reporting service renders the documents this service attaches.

**Depends on:** the kernel (events through the outbox), identity (people, roles, devices), the job service (schedules), the reporting service (attachments).

**Used by:** every module, the workflow engine, collaboration, KPI alerts, security events.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/notifications.md`).

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Category | فئة الإشعار | A group of notifications a person can control together: approvals, mentions, assignments, due dates, record updates, KPI alerts, security, system. Each module declares the categories it uses |
| Rule | قاعدة إشعار | When to notify (trigger), about what (entity and condition), whom (recipients), how (template and channels) |
| Trigger | المُطلِق | An **event** (`sales.order.approved`), a **schedule** (every Sunday 08:00), or a **date offset** (7 days before `contract.end_date`) |
| Recipient resolver | محدد المستلمين | A typed way to find people: a person field on the record, a role in the record's company and branch, the record's followers, the owner's manager, a fixed person, the party's contact (for portal users and external email) |
| Template | قالب | Subject and body in both languages, with placeholders; a short form for push, SMS and WhatsApp |
| Message | رسالة | One notification for one person on one channel, with its delivery status |
| Digest | الملخص اليومي | One message a day per person listing what is due, overdue and waiting for them |

```mermaid
flowchart LR
  EV[Event from outbox] --> RE[Rule engine]
  SC[Schedule / date offset<br/>job service] --> RE
  RE -->|condition true| RS[Resolve recipients<br/>check each can open the record]
  RS --> PF[Preferences, quiet hours,<br/>deduplication]
  PF --> Q[Message queue]
  Q --> IA[In-app bell]
  Q --> EM[Email]
  Q --> PU[Push]
  Q --> SM[SMS]
  Q --> WA[WhatsApp]
  EM & PU & SM & WA --> DL[Delivery status<br/>retries, monitor]
```

## 4. Business processes

### 4.1 A rule fires on an event

1. A module publishes an event through the outbox, for example `procurement.purchase_request.submitted`.
2. The rule engine finds the active rules of the event's company for that event, in order, and evaluates each rule's **condition** with the same condition builder the workflow engine uses (fields of the record, OR of AND groups; no SQL).
3. For each matching rule, the **recipients** are resolved. Each recipient must be able to open the record; anyone who cannot is dropped and the drop is counted in the rule's statistics. External recipients (a party contact) are allowed only for templates marked *external* and only on email, SMS or WhatsApp.
4. For each recipient and channel, the platform applies the person's **preferences** and **quiet hours** (§4.5), and the rule's **deduplication key** (by default rule + record + recipient within 10 minutes), then writes a **message** to the queue.
5. The template is rendered in the recipient's language. Placeholders respect the recipient's field rights: a hidden field renders as "—".
6. If the rule attaches a document, the reporting service renders the chosen print template **for that recipient** and the file is attached (email) or linked (other channels).

### 4.2 Scheduled rules and date reminders

- A **schedule** rule runs on the job service (for example every Sunday at 08:00 Riyadh). It selects records with a saved filter of the screen engine, not a query, and notifies about each (or about the list, as one message).
- A **date offset** rule watches a date field: "30, 7 and 1 days before `agreement.renewal_date`", or "1 day after `invoice.due_date` if unpaid". It can count calendar days or **business days** using the company's working calendar (Friday and Saturday weekend, public holidays as dated configuration).
- A reminder already sent for the same record, offset and date is never sent twice. If the date changes, the reminders are re-planned.

### 4.3 The daily digest

1. Each working day at 07:00 Riyadh time (company setting), the job service builds one digest per person who has something in it.
2. The digest lists, from every module: approvals waiting, tasks and jobs due today, overdue items, reminders due, unread mentions, and KPI alerts for that person's roles.
3. It is one email (and one push summary) in the person's language, with a link per item. Nothing in it repeats the instant notifications the person already read that day.
4. A person can turn the digest off, or move it to a different time.
5. **Group section (ADR-0010).** A person with the group permission (`consol.group.view`) also gets a **Group** section: the group KPIs that fired an alert or moved past their threshold, as aggregates per company in the reporting currency with the rate date, with a link to the Group overview. It never lists documents or party details from a company the person is not a member of. *My day* stays one company at a time (ADR-0009); the Group appears only here and on the owner's overview.

### 4.4 Delivery

1. The worker claims queued messages in batches and hands each to the channel adapter.
2. **In-app** messages appear at once in the bell, with an unread count; opening the item marks it read. The bell keeps 90 days.
3. **Email** is sent through the company's sender identity (§6 rule 5), with the sender name of the company and a reply-to of the person who acted, where there is one.
4. **Push** goes to every active device registration of the person (mobile app and browser). Registrations end at sign-out or after 60 days unused.
5. **SMS and WhatsApp** use short templates. WhatsApp messages outside a person's reply window use only templates approved by the messaging provider, and only for people who opted in (§6 rule 6).
6. A failed delivery is retried with back-off (1, 5, 30 minutes, then 4 hours). After the last try it is **failed** and visible in the delivery monitor; for mandatory categories, the platform falls back to the next channel (for example email when push fails).
7. Provider receipts (delivered, read, bounced) update the message status.

### 4.5 Preferences and quiet hours

- A person chooses, per category, which channels they want. The company sets the defaults per role.
- **Mandatory categories** (approvals assigned to me, security alerts, system notices) cannot be switched off in-app; the person may choose the other channel.
- **Quiet hours** (company default 22:00–07:00 Riyadh, and Friday) hold SMS, WhatsApp and push until the end of the quiet period, except messages of rules marked *urgent*. Email and in-app are never held.
- A person on leave (from the HR calendar, when that module exists) can turn on "away": notifications still arrive in-app, and their approvals follow the workflow engine's substitution.

### 4.6 One-tap actions

A notification of an approval task may carry **approve** and **reject** links (workflow decision 1). Each link is signed, single-use, tied to the task and the person, expires after 72 hours, and works only below the amount the company set. The action runs as a command with channel `email link` or `WhatsApp`, and the audit log shows it.

## 5. Data model (`notify` schema)

| Object | Key fields | Notes |
| --- | --- | --- |
| **category** | key, module, name_en/ar, mandatory, default_channels | Declared in code; global |
| **rule** | company, key, name_en/ar, category, trigger_kind (event, schedule, date_offset), event_key, schedule (cron + calendar), date_field, offsets (json: days, business_days, before/after), entity, condition (json), recipients (json list of resolvers), template, channels, attach_template, urgent, dedup_window, order, valid_from/to | Delivered per module as read-only defaults; companies copy and adjust, or switch a default off |
| **template** | company (null for delivered), key, subject_en/ar, body_en/ar, short_en/ar, external, whatsapp_template_ref | Placeholders `{{record.field}}`, `{{recipient.name}}`, `{{link}}` |
| **preference** | person, company, category, channels, digest_time, digest_on | One per person, company and category |
| **quiet_hours** | company, from, to, days, valid_from/to | Dated configuration |
| **device** | person, kind (ios, android, web), token_hash, label, last_used_at, ended_at | Ended at sign-out |
| **message** | company, rule, person or external address, channel, language, entity, record_id, subject, body, attachment_ref, dedup_key, status (queued, held, sending, sent, delivered, read, failed, cancelled), tries, next_try_at, provider_id, error, created_at | Partitioned by month; in-app messages are the bell |
| **digest_run** | company, person, day, items (json), group_section (json, null without the group permission), message | One per person per day |
| **sender_identity** | company, channel, from_name_en/ar, from_address or number, secret_ref, verified_at | Credentials live in the secrets store; only a reference here |
| **consent** | person or party contact, channel (sms, whatsapp), given_at, source, withdrawn_at | Required for WhatsApp; kept as evidence |

## 6. Rules

1. **No module sends directly.** The only way to send email, SMS, WhatsApp or push is a message in this service's queue. A guard test fails the build if a module imports a mail or messaging client.
2. **Rights before delivery.** A person is notified about a record only if they can open it at the time of sending. Template placeholders apply field rights.
3. **Both languages.** Every template has Arabic and English text; a template missing either cannot be published. The message uses the recipient's language (portal users and external contacts: the party's language).
4. **No duplicates.** Within its deduplication window, the same rule never sends the same record to the same person twice.
5. **Secrets.** Mail and messaging credentials are in the secrets store, never in a table, a template or code. Messages are sent as the company, never as a person's own mailbox.
6. **WhatsApp and SMS consent.** WhatsApp messages go only to people with a recorded opt-in; withdrawing it stops them at once. Business SMS follows the national sender-name registration; sender names are dated configuration per company.
7. **Times.** Schedules, reminders, digests and quiet hours are in Riyadh time; storage is UTC.
8. **Retention.** Message bodies are kept 1 year, delivery metadata 2 years (as the access log). Both are dated configuration.

## 7. Events

- Publishes: `notify.message.failed` (for the monitor), `notify.consent.given`, `notify.consent.withdrawn`.
- Listens to: every published event that a rule names; `collab.*` (mentions, comments, reminders); `workflow.task.*` and `workflow.sla.*`; `analytics.alert.fired`; `identity.security.*`.

## 8. Screens and authority

**Screens**
- The **bell** in the shell, and a full "My notifications" list.
- **My preferences:** categories × channels, digest time, quiet hours, devices.
- **Rules** (list and object page with a **test** action that renders the message for a chosen record and recipient without sending).
- **Templates** (bilingual editor with a preview in both directions).
- **Delivery monitor:** queued, held, failed, by channel and rule, with retry.
- **Sender identities and consent records** (company administrator).

**Who may do what**

| Role | May |
| --- | --- |
| Any user | Their own bell, preferences and devices |
| Process owner | Rules and templates of the categories their role owns, through approved change sets |
| Company administrator | All rules, templates, quiet hours, sender identities, the delivery monitor |
| Auditor | Read the delivery monitor and consent records |

Rule and template changes follow the same approval as screen changes (screen-engine decision 2).

## 9. Migration and parity

- Notification settings of earlier systems (event and SLA notifications, scheduled batches, email templates) are listed and re-created as rules and templates during each module's build. Queries in those settings become conditions and recipient resolvers.
- The 68 workflow notification settings in the legacy workflow library are part of the workflow parity test: each must be expressible as a workflow notification step using this service.
- Delivery history from earlier systems is not imported.

## 10. Acceptance checks for phase 03

1. An event rule with a condition notifies the right people, in their language, in-app and by email, and nobody who cannot open the record.
2. A placeholder for a field hidden from the recipient renders "—".
3. A date-offset rule sends 7 and 1 business days before a date, skips weekends and a configured holiday, and re-plans when the date changes.
4. The same event twice within the deduplication window sends one message.
5. A digest at 07:00 Riyadh contains approvals waiting and items due, from two modules, in one message.
5a. For a person with `consol.group.view` the digest has a Group section of aggregates only; for a person without it, the section is absent.
6. A person who switched off a non-mandatory category gets nothing for it; a mandatory category still arrives in-app.
7. A push held in quiet hours is delivered at the end of them; an *urgent* rule is not held.
8. A failing email adapter leads to retries, then **failed** in the monitor, and a retry from the monitor sends it.
9. A one-tap approval link works once, below the company's amount, and is refused after use, after expiry or above the amount.
10. A module that imports a mail client fails the guard test.
11. RLS: company B cannot read company A's rules, templates, messages, devices or consent records.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **Providers:** phase 03 delivers in-app, push and email. In development, email goes to the local mail catcher of the database tools. Real email, SMS and WhatsApp each need a provider the owner approves (no paid service without approval); the adapters are built when one is chosen.
2. **Daily digest:** on by default at 07:00 Riyadh on working days (Sunday–Thursday), and each person can turn it off.
3. **Mandatory categories:** approvals assigned to me, security alerts and system notices cannot be switched off in-app; everything else can.

## 12. Changes recorded after ADR-0010 (9 Dec 2026)

Applied at the start of phase 03: the digest's Group section (§4.3 step 5, `digest_run.group_section`, check 5a). Design-language tone applies to notification text: plain, warm and short, verb-first on links and buttons, terms explained rather than abbreviated.
