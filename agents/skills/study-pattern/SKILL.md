---
name: study-pattern
description: Learn system design patterns while working. Use when the user wants to understand the theory behind what they're building, debugging, or reviewing. Triggers on "what pattern is this", "study this", "learn the pattern", "theory behind", "why does this work", or when explicitly invoked with /study-pattern. Also activate proactively when the user is doing infrastructure work and would benefit from connecting it to theory.
---

# Study Pattern

Help the user learn system design patterns by connecting their current work to theory. The goal is to build deep understanding over time by making connections explicit and creating Anki cards for long-term retention.

## When to use

- User is debugging/building something and wants to understand the underlying pattern
- User asks "what pattern is this?" or "why does this work?"
- User wants Anki cards about a pattern (write them with the `anki-cards` skill format)
- User is reviewing code and wants to understand design decisions
- Proactively when the user is doing infrastructure work that maps to a classic pattern

## Workflow

### Step 1: Identify the Pattern

Based on what the user is working on, identify:
1. **The pattern name** (canonical name used in system design)
2. **What problem it solves**
3. **The tradeoffs** (what you gain vs. what you give up)
4. **Failure modes** (how it breaks)

### Step 2: Connect to User's Context

Map the abstract pattern to concrete examples in the user's infrastructure:
- Reference specific systems (ARC, Artifactory, SLSA, ECR, etc.)
- Point to files/configs if relevant
- Explain how the pattern manifests in their codebase

### Step 3: Assess Anki-Worthiness

Determine if this should become an Anki card:

**Add to Anki if:**
- It's a fundamental pattern that appears across many systems
- Understanding it helps debug or design future systems
- It's a tradeoff that's easy to forget
- It's a failure mode that's non-obvious

**Don't add to Anki if:**
- It's a specific config value (lookup, not memorize)
- It's a one-off implementation detail
- It's already covered by an existing card
- It's obvious once you understand the basics

### Step 4: Output

Provide a structured response:

```markdown
## Pattern: [Pattern Name]

**What it is:** [1-2 sentences]

**Problem it solves:** [Why does this pattern exist?]

**In your infrastructure:** [Concrete example from the current infrastructure]

**Tradeoffs:**
- Gain: [What you get]
- Give up: [What you sacrifice]

**Failure modes:**
- [How it can break and why]

**Related patterns:** [Patterns often used together or as alternatives]

---

## AI Relevance Assessment

**Still worth learning:** [Yes/Partially/No]

**Reasoning:** [Why this pattern matters (or doesn't) in an AI-assisted world]

Consider:
- **Judgment calls:** Does applying this pattern require human judgment that AI can't easily replicate? (e.g., understanding business context, making risk/cost tradeoffs)
- **Debugging depth:** Will understanding this help you debug when AI-generated solutions fail?
- **System design authority:** Is this knowledge needed to evaluate AI suggestions and catch bad recommendations?
- **Collaboration leverage:** Does knowing this make you more effective when working WITH AI (better prompts, faster validation)?
- **Diminishing value:** Could AI reliably look this up or derive it on demand, making memorization less valuable?

**AI-era spin:** [If partially relevant, how should the learning focus shift? e.g., "Focus on failure modes over implementation details" or "Learn the 'why' since AI handles the 'how'"]

---

## Anki Assessment

**Worth memorizing:** [Yes/No]
**Reason:** [Why or why not]

**Suggested card(s):** (Q-A-Context format, see the `anki-cards` skill)

- **Q:** [One question]
- **A:** [Short, precise answer, about 20 words max]
- **C:** [Optional: concrete example or caveat]

- **Q:** [Question about a trade-off or failure mode]
- **A:** [Answer]
```

## Example Interaction

**User:** I'm debugging why our runners sometimes scale too slowly. What pattern is this?

**Response:**

## Pattern: Event-Driven vs Polling Architecture

**What it is:** Two approaches to reacting to changes: push (events notify you) vs pull (you periodically check).

**Problem it solves:** How do systems communicate state changes? Polling is simple but has latency. Events are responsive but need infrastructure.

**In your infrastructure:** ARC supports both:
- Pull-driven: `PercentageRunnersBusy` polls GitHub API every `syncPeriod` (default 1m)
- Webhook-driven: GitHub pushes `workflow_job` events, scaling happens immediately

You're seeing latency because pull-driven scaling has inherent delay equal to syncPeriod.

**Tradeoffs:**
- Gain (polling): Simpler, no webhook infrastructure needed, works through firewalls
- Give up (polling): Latency, API rate limit consumption
- Gain (events): Immediate response, no rate limit concerns
- Give up (events): Need webhook endpoint, handle delivery failures, anti-flapping logic

**Failure modes:**
- Polling: Rate limiting exhausts quota → scaling stops
- Events: Webhook endpoint unreachable → events lost, need duration-based cleanup

**Related patterns:** Circuit breaker (for handling event delivery failures), exponential backoff (for rate limiting)

---

## AI Relevance Assessment

**Still worth learning:** Yes

**Reasoning:** AI can explain what polling vs events are, but can't make the judgment call for your system. The right choice depends on your rate limit budget, latency SLOs, and operational capacity — context AI doesn't have. When AI suggests "just add webhooks" and it breaks, you need to understand why webhook delivery fails and how to design fallbacks.

**AI-era spin:** Focus less on implementation mechanics (AI can generate the webhook handler code) and more on: (1) recognizing which approach fits your constraints, (2) debugging delivery failures, (3) designing hybrid approaches when pure push or pull doesn't fit.

---

## Anki Assessment

**Worth memorizing:** Yes
**Reason:** Fundamental pattern that appears everywhere (databases, queues, APIs). Understanding the tradeoff helps you debug latency issues and choose the right approach.

**Suggested card(s):**

- **Q:** What is the main trade-off between polling and event-driven scaling?
- **A:** Polling is simple but adds latency and uses rate limit. Events react at once but need delivery infrastructure.
- **C:** ARC example: `PercentageRunnersBusy` polls the GitHub API. Webhook-driven scaling uses `workflow_job` events.

- **Q:** In ARC, why can runners scale slowly when jobs are queued?
- **A:** Pull-driven scaling sees new jobs only once per `syncPeriod` (default 1 minute).
- **C:** Webhook-driven scaling reacts to `workflow_job` events at once.

---

## Updating theory-mapping.md

If project instructions configure a `theory-mapping.md` notes file, check whether the pattern is already recorded there before offering to add it:

```bash
grep -i "[pattern name]" "<configured theory-mapping.md path>"
```

If not present and worth adding, offer to add it:
> "This pattern isn't in your theory-mapping.md yet. Want me to add it?"

## Creating Anki Cards

When the user confirms they want Anki cards, follow the `anki-cards` skill. It is the single source for the card format, the review-history rules, and the print format.

In short:
- Use the Q-A-Context format: one question, a short precise Answer, optional Context.
- Split important content into more cards. Small cards must still build deep knowledge: ask for mechanisms, trade-offs, and failure modes.
- Put the concrete infrastructure example in Context.
- Tag with `system-design::<category>`.

## Proactive Triggers

When the user is working on these areas, consider suggesting pattern study:

| User is working on | Suggest studying |
|--------------------|------------------|
| Scaling configs | Horizontal scaling, autoscaling policies |
| Failover/DR | Active-passive, DNS failover, RPO/RTO |
| Timeouts/retries | Circuit breaker, exponential backoff, idempotency |
| Load balancing | L4 vs L7, health checks, connection pooling |
| Caching | Cache invalidation, TTL, consistency |
| Security | Zero-trust, mTLS, admission control |
| Observability | RED/USE methods, SLI/SLO, cardinality |

Only suggest proactively when it would genuinely help the user's understanding — don't interrupt flow with obvious patterns they already know.

## Tone

- Teach, don't lecture
- Connect to their specific context
- Be honest about Anki-worthiness — not everything needs a card
- Keep it practical — theory serves understanding, not the other way around
