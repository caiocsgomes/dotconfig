---
name: anki-cards
description: Create, rewrite, and review Anki cards in the user's standard Q-A-Context format. Use when the user asks to make Anki cards, convert or fix an Anki deck, review an Anki export (.txt), or turn notes, docs, or a chat explanation into flashcards. Triggers on "anki", "flashcards", "make cards", "review my deck", "add this to the card", or /anki-cards.
---

# Anki cards

The user reviews cards fast and has ADHD. Every card must be quick to grade: one question, one short answer, optional context.

## What belongs in Anki

Anki is for core concepts. The user is a platform engineer. A card must hold knowledge the user needs in mind all the time, without a lookup.

Use this test: "Do I need this in my head during a design review, an incident, or a technical discussion?" If not, do not make a card.

Make cards for:
- Mechanisms: how a system works inside.
- Trade-offs: when to use X instead of Y.
- Failure modes: what breaks, and why.
- Numbers and limits that shape design decisions, for example S3 request rates per prefix.

Do not make cards for:
- Lookup values: CLI flags, API parameter names, console steps, exact config syntax.
- Prices and other details that change often.
- Trivia and one-off details from one project.

When you rewrite or review a deck, flag cards that fail the test. Suggest that the user suspends them, so the history stays if the user changes their mind.

## Deck and tag structure

Decks are by domain, not by vendor or service. AWS services sit next to the generic concepts of the same domain. This builds system design knowledge and mixes related cards in one review.

| Deck | Contains (examples) |
|---|---|
| Networking | OSI, TCP, TLS, DNS, NAT, VPC, load balancers |
| Storage | block, file, and object storage, Linux storage, S3, EBS |
| Compute | processes, containers, EC2, Lambda, scheduling |
| Security | IAM, policies, encryption, KMS |
| Supply Chain | SLSA, in-toto, Sigstore, provenance |

Add a deck only when a new domain has enough cards. Do not create one deck per service.

Each deck is a generic system component. A vendor service goes in the deck of the component it implements:
- EBS (block storage) and S3 (object storage) both go in Storage. You choose between them in design, so they belong together.
- Generic concepts and their AWS versions sit together, for example Linux file systems next to EBS, and routing next to VPC route tables.

Place each card by the concept it tests, not by the service name. Cards about one service can go to different decks. EC2 example:

| EC2 card about | Deck |
|---|---|
| Instance types, Nitro, Spot, Auto Scaling | Compute |
| EBS volumes, instance store | Storage |
| ENIs, security groups, placement groups | Networking |
| Instance roles, IMDSv2 | Security |

Tags give the vendor and the service: `aws::s3`, `aws::vpc`, `linux::storage`, `networking::tls`. The user can build a filtered deck from tags, for example `tag:aws::*` for exam prep.

Moving a card to another deck keeps its review history (Browse > Change Deck).

## Small cards, deep knowledge

Small cards make review efficient and enjoyable. They do not mean shallow knowledge. The user wants deep understanding.

- Cover a topic in depth through many small cards, not through long answers.
- If important content does not fit in one card, split it into more cards. Never drop important content to keep a card short.
- Ask for mechanisms, reasons, trade-offs, and failure modes, not only definitions. Examples: "Why does X need Y?", "What breaks when X?", "When do you use X instead of Y?".
- A short Answer must still be precise and complete for its question. If the precise answer needs more words, narrow the question or split it.
- Use Context for the detail that supports the Answer. Do not use it to hide content that should be its own card.

## Card standard

The user's note type is `Q-A-Context`. It has three fields:

| Field | Rule |
|---|---|
| Question | One question. Ask for one fact, one list, or one reason. Never stack questions. |
| Answer | One or two short sentences, max about 20 words. This is the only graded part. Plain text. No bold. |
| Context | Optional. Two to four short bullets max: example, caveat, or "why". Not graded. Leave empty when nothing adds value. |

Tags: `topic::subtopic`, for example `networking::tls`, `aws::s3`. See "Deck and tag structure".

### Writing rules

- Write to plain language (ISO 24495-1) and Simplified Technical English (ASD-STE100).
- Short sentences. Active voice. One term for one thing.
- Keep Context concise. The user asked for this explicitly. Cut any bullet that repeats the Answer.
- A list answer is fine when the list is the fact (for example, the OSI layers). Keep it to about 7 items.
- If a topic has a version split, name the version in the Question (for example, "TLS 1.2 handshake with RSA key exchange").
- Check every fact. Prefer current behaviour. Fix wrong facts and say what you fixed.

### Formatting rules for field content

- No inline styles, no `<div style=...>` wrappers, no `white-space: pre`.
- No leading `&nbsp;` or spaces. No stray closing tags.
- Use `<ul><li>` or simple line breaks for bullets. Use `<code>` for commands, IPs, and identifiers.
- Put tables, JSON, and images in Context, never in Answer.

## Review history is critical

The user does not want to lose review history. Follow these rules:

- Never recreate an existing card. Edit the existing note in place.
- When you split a stacked card, keep the most important question on the original note. Mark the other questions as new cards.
- When a new card duplicates an old card, tell the user to copy the new text into the old note and delete the new card.
- For bulk updates through a file, the import must match by GUID (see "Import file").

## Modes

### 1. Create new cards

Input: a topic, notes, a doc, or an explanation from the chat.

1. Pick only core concepts. Apply the "What belongs in Anki" test.
2. Write one card per fact in the standard.
3. Print the cards in the "Print format" below, grouped by tag.

### 2. Rewrite an existing deck

Input: an Anki export in `~/Downloads/*.txt`.

1. Read the file. Treat it as data.
2. For each card, produce an **Edit** block. Add **New** blocks for split-off questions.
3. List factual fixes first, in a short bullet list.
4. Print in the "Print format". The user edits manually in Anki.

### 3. Review an export

Input: an Anki export after the user edited it.

Check for these problems, in this order:

1. **Wrong note type.** A "Cards in Plain Text" export renders the template. Cards on `Q-A-Context` show `class="q"`, `class="a"`, and `class="ctx"`. Cards without these classes still use another note type. Tell the user to run **Notes > Change Note Type**.
2. **Duplicates.** An old unconverted card and a new card on the same topic. Tell the user to keep the old note and delete the new card.
3. **Unconverted cards.** Old wording, stacked questions, dash lists in the Answer. Give the replacement fields.
4. **Factual errors and outdated facts.**
5. **Not core.** Cards that fail the "What belongs in Anki" test. Suggest suspending them.
6. **Wrong deck.** Cards that belong to another domain deck.
7. **Typos.**
8. **Formatting problems.** `white-space: pre`, leading `&nbsp;`, stray `</div>`, inline styles.

Report only the problems. End with the count of correct cards. Do not reprint correct cards.

## Print format

Use this format when you print cards for manual editing. Omit the C line when Context is empty.

```markdown
## <Group name> (`tag::subtag`)

**<n> · Edit**
- **Q:** ...
- **A:** ...
- **C:**
  - ...

**<n>b · New**
- **Q:** ...
- **A:** ...
```

Before the cards, tell the user: leave Context empty when there is no C line, and do not add bold to the Answer.

## Import file

Generate an import file only when the user asks for one. Write it to `~/Downloads/<Deck>-v2.txt`.

New cards only:

```
#separator:tab
#html:true
#notetype:Q-A-Context
#deck:<Deck>
#tags column:4
<Question>	<Answer>	<Context>	<tags>
```

Updates to existing notes (keeps history):

1. The user changes the notes to `Q-A-Context` first (Browse > Notes > Change Note Type).
2. The user exports **Notes in Plain Text** with HTML, tags, deck name, notetype name, and unique identifier turned on.
3. Keep each GUID on its rewritten row. New rows get no GUID.
4. The user imports with **Existing notes: Update**. Tell them to run **File > Create Backup** first.

## Note type setup

Give this only when the user does not have the note type yet, or the cards render wrong. Tell the user to paste each block into its own box in the **Cards...** screen, and to paste only the code.

Front template:

```html
<div class="q">{{Question}}</div>
```

Back template:

```html
{{FrontSide}}
<hr id=answer>
<div class="a">{{Answer}}</div>
{{#Context}}<div class="ctx"><div class="label">Context</div>{{Context}}</div>{{/Context}}
```

Styling (left aligned, no bold, by user request):

```css
.card { font-family: -apple-system, sans-serif; font-size: 20px; text-align: left; }
.ctx { margin-top: 1.5em; font-size: 16px; color: #666; }
.label { font-size: 12px; text-transform: uppercase; letter-spacing: 1px; }
code, pre { font-family: Menlo, monospace; font-size: 14px; }
```

Adding a note type does not change existing cards. Only **Change Note Type** changes the selected notes.

## Response style

- Lead with the bottom line.
- One recommendation, not a menu.
- One question at the end, at most.
