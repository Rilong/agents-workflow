---
name: grill
description: "Interview the user in rounds until you share one understanding of a feature, then write it down as a spec (and glossary terms or ADRs where they crystallise). First phase of the agent-orchestration pipeline, before ba plans. Use when starting a feature, when a request is vague, or when the user says grill, grill me, stress-test, shared understanding. Українською: допитай мене, грилінг, уточни вимоги, спільне бачення, обговорімо фічу."
---

# Grill

Interview the user relentlessly until you reach a **shared understanding** of what to build, then write it down so `ba` can plan from it. You run this yourself, in the main session: only you can talk to the user. Adapted from Matt Pocock's `grilling` and `domain-modeling` skills (MIT, see `THIRD_PARTY_NOTICES.md`).

## Before the first round

Read what already exists, so you never ask what the repo can answer: the project's `AGENTS.md` / `CLAUDE.md`, the ADR index and the ADRs for the area, the product docs (PRD, existing specs), `CONTEXT.md` if the project has one, and the code the feature touches. Delegate wide searches to an `Explore` subagent.

## Rounds

Map the feature as a **design tree**: every decision branches into the decisions that hang off it. The **frontier** is every decision whose prerequisites are already settled. Ask the whole frontier in one round, numbered, each with your recommended answer, then wait.

```
❓ **Q1** - **<question title>**: <question, with the options if there are any>

➡️ <your recommended answer and why, in one line>

---

❓ **Q2** - ...
```

- When a decision has real alternatives, put 2–3 options in the question, each with its trade-off (complexity, risk, cost, what it rules out later), and lead with your recommendation.
- A question that depends on another open question waits for a later round.
- **Facts are your job, decisions are the user's.** Look up anything the code or docs can answer (with a subagent if it's wide) and don't block on it: ask the rest of the frontier meanwhile.
- Write the questions in the user's language.

### What to dig into

- **Behaviour**: who does what, what they see, what happens on success. Ask for concrete scenarios, then invent edge-case scenarios that force a boundary: empty, too long, duplicate, another user's data, the AI call fails or is slow, two tabs at once.
- **Scope**: what is explicitly *not* in this feature.
- **Language**: when the user uses a vague or overloaded term, propose one precise term. When a term conflicts with the glossary or the code, say so: "The code calls this X, you said Y: which is right?"
- **Fit with decisions**: when an answer contradicts an ADR or a rule in `AGENTS.md`, call it out and ask whether to follow the ADR or replace it.

## Writing it down, as it settles

- **Glossary**: if the project keeps a `CONTEXT.md`, add a term the moment it is resolved ([format](CONTEXT-FORMAT.md)). It is a glossary only: no implementation details. If the project has none, ask once whether to start one; don't create it silently.
- **ADRs**: offer one only when the decision is hard to reverse, surprising without context, and the result of a real trade-off. Follow the project's existing ADR format, numbering and index (for example `docs/adr/` + `docs/ADR.md`). Write it only after the user agrees.

## Done

The session is done when the frontier is empty: every branch visited, nothing silently assumed. Then:

1. **Size check.** If the shared understanding has more than 3 acceptance criteria or several independent rules, the item is too big (see Item size in the `backlog` skill). Propose keeping the first slice in this item and adding the rest to the backlog as new items, listed with type and title. Narrow the scope only with the user's yes; what they keep in stays in.
2. Summarise the shared understanding in a few lines and ask the user to confirm it. Don't move on without a yes.
3. Write the spec with the `writing-specs` skill: its format, location and rules for requirements and scenarios. Every scenario agreed in the rounds becomes one numbered GIVEN/WHEN/THEN scenario there.
4. Hand the spec path to `ba` (step 2 of `agent-orchestration`).
