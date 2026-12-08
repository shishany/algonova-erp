# Collaboration — التعاون: التعليقات والإشارات والمرفقات

| | |
| --- | --- |
| **Layer** | Core service (`core/collaboration`, `collab` schema) |
| **Phase** | 03 (Engine): attachments, notes, comments, mentions, following; 08: email into a record |
| **Status** | Reviewed by the owner; decisions taken (see the last section and ADR-0006) |
| **Replaces in architecture** | The collaboration row of §4 points here |
| **Owner decisions** | Taken 8 Dec 2026: every recommendation in §11 accepted, with the file-storage correction (ADR-0006) |

## 1. Purpose and scope

People talk about records where the records are. On any record they can open, they can:
- attach files and keep a checklist of the documents a record needs
- write notes for themselves or their team, with a reminder
- comment, reply and mention a colleague
- follow the record and see what changed since their last visit

Everything stays with the record, in one timeline, under the same rights as the record itself.

**In scope**
- **Attachments:** files on any record, categories, versions, a required-document checklist, virus scanning, share links for outsiders.
- **Notes:** private or shared notes, with a reminder and a "done" mark.
- **Comments:** threads on a record, with one level of replies, an "acknowledge" reaction and mentions.
- **Following:** who follows a record, unread markers and an "also viewing" indicator.
- The collaboration part of the history timeline on every object page.
- Email into a record (phase 08).

**Out of scope**
- Sending messages: the notifications service. Collaboration publishes events; notifications decides who hears about them and how.
- Workflow notes and attachments on an approval action: the workflow engine stores them with the action and shows them in the same timeline.
- Field changes: the audit service.
- Team chat outside records: the company's own chat tool.
- Questions on a KPI value: the reporting and KPI service, which uses comment threads from this service.

**Depends on:** the kernel (commands, events), identity and roles, the screen engine (entities, page types), the audit service (timeline, access log).

**Used by:** every module, automatically, for every entity the screen engine declares.

## 2. Provenance

The source comparison for this specification is kept in the research repository (`algonova-erp-research/provenance/collaboration.md`).

## 3. Concepts

| Term | Arabic | Meaning |
| --- | --- | --- |
| Attachment | مرفق | A file on a record. It has a category and one or more versions |
| Category | تصنيف المرفق | Sets which file types are allowed, the size limit, the data classification and the retention class |
| Document checklist | قائمة المستندات المطلوبة | The documents a record type needs, each with a state: required, received, not needed |
| Note | ملاحظة | Text on a record. Private (only the author) or shared (everyone who can open the record). It may have a reminder |
| Comment | تعليق | A message in the record's thread. Replies are one level deep |
| Mention | إشارة | `@name` in a comment or note. It notifies that person |
| Follower | متابع | A person who hears about new comments, attachments and status changes on the record |
| Share link | رابط مشاركة | A time-limited link that lets an outsider see one file or a read-only view of one record |

**Where a record's collaboration lives.** Every item points to its record by `(entity, record_id)`, the same key the screen engine and the audit service use, and carries the record's `company_id`, so RLS applies. On top of RLS, **reading an item requires the right to open its record**, checked through the entity's own row scope. No item has rights of its own beyond that, except private notes (author only).

```mermaid
flowchart LR
  R[Record<br/>e.g. purchase order] --- A[Attachments<br/>versions, checklist]
  R --- N[Notes<br/>private or shared]
  R --- C[Comment thread<br/>replies, mentions]
  R --- F[Followers<br/>unread marker]
  A & N & C --> E[Events] --> NT[Notifications]
  A & N & C --> T[History timeline<br/>audit service]
```

## 4. Business processes

### 4.1 Attaching a file

1. The user drops one or more files on the record (or on a checklist line) and picks a category. The category suggests itself from the checklist line or the file type.
2. The browser uploads straight to private storage with a short-lived upload grant. The file never passes through the database.
3. The platform records the attachment: name, category, size, type, checksum and the uploader. The file is marked **pending scan**.
4. A background scan checks the file. A clean file becomes **available**. An infected file is **quarantined**: it cannot be opened, and the uploader and the company administrator are told.
5. Uploading a file with the same name in the same category asks: **new version** or **separate file**. A new version keeps every earlier version readable.
6. An attachment is never deleted by a user. It can be **withdrawn** with a reason. A withdrawn file disappears from the record but stays in history for people with the audit right, until its retention ends.

**Rules that use attachments.** A screen-engine rule can require an attachment of a given category before save, submit or a status change (for example "no supplier invoice without the scanned invoice"). The document checklist is the visible form of these rules.

### 4.2 Document checklist

1. A record type declares its checklist in its definition (for example a job: "signed quotation", "client authorisation letter"). Companies may add lines through the screen engine's change sets.
2. Each line on a record is **required**, **received** (a file is attached) or **not needed** (with a reason, by someone with the right).
3. A line can be visible on the portal, so a client uploads the document themselves. The upload follows §4.1.
4. Rules and workflow conditions can ask "is the checklist complete?".

### 4.3 Notes

1. A note is private by default for the author, or shared with everyone who can open the record.
2. A note may have a reminder date and time (Riyadh time). At that time, the notifications service tells the author, and any people or roles the note is assigned to.
3. A note can be marked **done**. Done notes stay in the timeline.
4. The author may edit a note. Every earlier text is kept in history.

### 4.4 Comments and mentions

1. Any user who can open the record can comment. A reply is attached to a top-level comment; replies are not nested further.
2. Typing `@` suggests people **who can open the record**. A mention of someone who cannot open it is not offered silently: the author sees "this person cannot see this record" and may send a **share request** to someone with the right to grant access. A mention never widens access.
3. Mentioning a role or a team (`@finance-approvers`) notifies its current members who can open the record.
4. A comment can carry attachments. They follow §4.1 and appear in both places.
5. The author may edit a comment for 15 minutes; after that, a correction is a new comment. Every version is kept. A comment can be **withdrawn** by its author or a moderator with a reason; the thread shows "comment withdrawn".
6. A reader can mark a comment **acknowledged** (one reaction, with a count and the names).
7. Comments are plain text with light formatting (bold, lists, links). No scripts, no embedded HTML. Text in Arabic and English is shown in its own direction.

### 4.5 Following and unread markers

1. The creator, the current assignee or owner field, every approver of a running workflow, and every person mentioned follow the record automatically. Anyone else who can open it can follow it.
2. Followers are told (through notifications) of new comments, new attachments, status changes and completed checklist lines, according to their preferences.
3. Each person has a "last seen" time per record. Lists and the record page show an **unread** marker when something new arrived since then.
4. When two people have the same record open, each sees an **also viewing** indicator. It never locks: concurrent edits are handled by the record's `version`.

### 4.6 Sharing with someone outside

1. A user with the share right creates a share link for one file or for a read-only view of one record (the fields of a named print template).
2. The link has an expiry (default 7 days, maximum 30), an optional one-time code sent to the recipient's email or mobile, and an optional download limit.
3. Every opening is written to the access log. The link can be revoked at any time.
4. Files classified *sensitive* cannot be shared by link.

### 4.7 Email into a record (phase 08)

Each record can show an address such as `po-2026-00045@in.<company domain>`. An email sent to it becomes a comment from the sender (matched to a person or a party contact), with its attachments. Mail from unknown senders waits for a person to accept it.

## 5. Data model (`collab` schema)

All tables are company data with the standard columns (`docs/design/core/data-model-conventions.md`).

| Object | Key fields | Notes |
| --- | --- | --- |
| **attachment_category** | key, name_en/ar, allowed_types, max_size_mb, classification (normal, personal, sensitive), retention_class, portal_visible | Delivered per module; companies add their own |
| **attachment** | entity, record_id, category, title, current_version, checklist_line, status (pending_scan, available, quarantined, withdrawn), withdrawn_reason | One row per file on a record |
| **attachment_version** | attachment, version_no, storage_key, file_name, mime_type, size_bytes, sha256, scan_result, scanned_at, uploaded_by, uploaded_at | Never changed after the scan |
| **checklist_definition** | entity, line_key, label_en/ar, category, required_when (condition), portal_visible, order | System lines global; company lines per company |
| **checklist_line** | entity, record_id, definition, state (required, received, not_needed), reason, attachment | One per definition line per record |
| **note** | entity, record_id, body, visibility (private, shared), remind_at, assigned_to (people, roles), done_at, done_by | Edits kept as versions in history |
| **comment** | entity, record_id, parent (nullable), body, mentions (people), mention_roles, edited_until, withdrawn_at, withdrawn_by, withdrawn_reason | Parent must be a top-level comment |
| **comment_reaction** | comment, person, kind (`acknowledge`) | Unique per comment and person |
| **follower** | entity, record_id, person, reason (creator, owner, approver, mentioned, manual), muted | Unique per record and person |
| **record_seen** | entity, record_id, person, last_seen_at | Drives unread markers; not audited |
| **share_link** | target (attachment or record view), template, token_hash, expires_at, one_time_code_to, max_downloads, downloads, revoked_at | The token is stored only as a hash |

**Storage.** Files live in a private object store behind a storage adapter (§6 rule 1). The storage key is `<company>/<entity>/<record_id>/<attachment>/<version>`; the bucket is never public. Downloads use short-lived signed URLs issued after the record right is checked.

## 6. Rules

1. **Storage adapter.** The service talks to object storage through one adapter (upload grant, signed read, delete at retention end). The first adapter is the storage of the local database stack (the Supabase CLI on Docker, on the owner's laptop; ADR-0001, ADR-0006). Nothing is stored in any cloud. Moving to Algonova's own host later (self-hosted Supabase storage or another object store) changes only the adapter's configuration, not the modules.
2. **Size and type.** The category sets the allowed types and size; the platform default is 25 MB per file and common office, image and PDF types. Executable files are always refused.
3. **Rights follow the record.** Reading an item needs the right to open the record (`view`). This service adds three actions to every entity in the permission catalogue (security spec §3.1): `comment` (included with `view` in the role templates), `attach` and `share`. Field rights apply: an attachment field hidden from a role is absent for that role.
4. **Classification.** An attachment in a *sensitive* category is visible only to roles with the sensitive right on that entity, and each opening is logged as a sensitive view.
5. **Nothing is deleted.** Attachments and comments are withdrawn, never deleted. Removal happens only at the end of retention, by a logged job (audit spec §6 rule 5).
6. **Personal data.** When a person's data must be erased, their name in comments and notes is pseudonymised by a logged command; business files stay under their retention.
7. **Edits are history.** Every edit of a note or comment, every new version and every withdrawal writes a change in the audit service.
8. **Storage watch.** The storage used per company is shown to the company administrator, with a warning at 80% of the company's quota (dated configuration). While the platform runs locally, the owner's nightly backup covers the stored files as well as the database.

## 7. Events

- `collab.attachment.added`, `.version_added`, `.withdrawn`, `.quarantined`
- `collab.checklist.completed`, `collab.checklist.line_changed`
- `collab.note.added`, `collab.note.reminder_due`
- `collab.comment.added` (with the mentioned people and roles), `.withdrawn`
- `collab.share.created`, `.opened`, `.revoked`

The notifications service listens to all of these. Listens to: `document.status_changed` (to tell followers), `workflow.task.created` (to make approvers followers).

## 8. Screens and authority

**Screens**
- On every object page: the **Activity** side panel (comments, notes, attachments, followers) and the collaboration items in the **History** tab.
- Attachments tab on every object page, with the checklist on top.
- "My notes and reminders" worklist.
- "Mentions" worklist (where I was mentioned, unread first).
- Share links (per record, and a company list for administrators).
- Attachment categories and checklist definitions (configuration, through change sets).
- Quarantine monitor and storage use (company administrator).

**Who may do what**

| Role | May |
| --- | --- |
| Any user who can open the record | Read its shared notes, comments and available attachments; follow; comment (with `comment`, which the role templates include) |
| User with `attach` on the entity | Add attachments and versions; withdraw their own |
| User with `share` on the entity | Create and revoke share links |
| Process owner | Mark checklist lines "not needed"; withdraw any comment in their area, with a reason |
| Company administrator | Categories, checklists, quarantine, storage use |
| Auditor | Withdrawn items and their history |

## 9. Migration

- Files from earlier systems are imported per record with a category and `source = import`. Their checksum is computed on import, and they are scanned like any upload.
- Notes and comments from earlier systems are imported as notes with their original author name and date in the text, marked "imported".
- The required-document states of earlier systems map to the checklist (required, received, not needed).

## 10. Acceptance checks for phase 03

1. A file uploaded to a record is stored in private storage, scanned, versioned on a second upload, and readable only by people who can open the record.
2. An EICAR test file is quarantined and cannot be downloaded.
3. A rule requiring an attachment of a category blocks submit until the file is there; the checklist shows the line as received afterwards.
4. A mention offers only people who can open the record; a mention of someone without access produces a share request, not access.
5. A private note is invisible to everyone but its author, including administrators, in the app and the API.
6. A reminder on a note produces a notification at the right Riyadh time.
7. A withdrawn comment shows "comment withdrawn" to readers and its text to auditors.
8. A share link expires, can be revoked, and every opening is in the access log.
9. RLS: company B cannot read company A's attachments, notes, comments, followers or share links, and cannot get a signed URL for A's file.

## 11. Decisions taken (owner, 8 Dec 2026)

1. **File storage:** use the private storage of the local database stack (Supabase CLI on Docker) now, behind the storage adapter, and move it to Algonova's own host when that is chosen (decided, ADR-0006, correcting the draft that named a hosted plan). Nothing depends on a cloud service, and the move touches only the adapter.
2. **Mentions and access:** a mention never widens access; mentioning someone who cannot open the record offers a share request, rather than giving them read access to the thread.
3. **Email into a record:** deferred to phase 08. It needs an inbound mail domain and a provider, which is a paid service decision.
