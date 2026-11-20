---
inclusion: fileMatch
fileMatchPattern: 'lessons/**/slides*.md'
---

# Lesson Slide Writing Style
Applies to every Slidev deck (`slides.md`, `slides-*.md`) under `lessons/`. The goal is to write slides that read as if the course author wrote them. The author teaches live, in person, with speaker notes as the script. Slides are prompts for conversation, not documentation.

Technical Slidev rules (single `<script setup>`, `---` separators, SVG hover) are in the `slidev-lesson-slides` memory. Markdown line-break rules are in `markdown-line-breaks.md`. This file covers voice, structure and formatting only.

## Voice
- Terse and telegraphic. Fragments over sentences. Drop articles and auxiliaries when meaning stays clear: "Fast to compute in one direction.", "Tx signer decides max gas ready to consume."
- Direct, conversational, a bit wry. Humour is light and short: "Price mechanism: undefeated.", "Free as speech, not as beer", "Oops. Consensus?", "Because on-chain bugs are forever 💍".
- Address the audience directly when posing work: "We'll repeat in Foundry.", "Think back to `Counter.sol`", "Shout the answer."
- Pose questions on slides to make the room think rather than stating the answer: "More constraints?", "What if `goal == 0`?", "Genius idea, or bad idea?", "Pros / cons? Trade-offs?"
- Teach by building a running example and introducing each language/tool feature as the answer to a question the project raises (see Lesson 5's `Escrow`). Do not produce reference-style lists of features.
- Use "we" for the shared journey, imperative for instructions ("Go to", "Paste", "Hash it").
- Use British spelling (`Centralised`, `optimising`).
- Plain words, not marketing words. Name the mechanism.

## Deck structure
- Frontmatter of the first slide:
  ```yaml
  ---
  theme: default
  title: "Lesson N — Title"
  info: |
    In-person Ethereum & Solidity course.
    Lesson N: one-line summary.
  class: text-center
  transition: slide-left
  mdc: true
  ---
  ```
  Add `lineNumbers: true` for decks heavy in code.
- Title slide: `# Main title`, then `### Subtitle` (or `##`), then the line `Lesson N · Ethereum & Solidity for developers`.
- Multi-file decks (Lesson 1): a root `slides.md` holds the title, intro and take-home, and pulls in topic files with `src: ./slides-topic.md`. Each topic file starts with a `layout: section` slide.
- Section slide: `layout: section`, then `# N. Topic name`, then a one-line tagline on the next line. Taglines are short and punchy: "The tamper-evident fingerprint", "No server, no single point of failure".
- Early slides: a "Why" / "Today's problem" / "Recap" slide that motivates the lesson with 3-5 bold-keyword bullets.
- Closing slide: `layout: center`, `## Take-home`, a concrete exercise (numbered steps or one command chain), and a pointer to the next lesson ("Bring your answer to **Lesson 2 — Why Ethereum**.", "Next lesson: we break it on purpose.").
- Slide titles are short noun phrases or a question: `# Gas`, `# Project layout`, `# Read vs write`, `# Four things to notice`, `# Feature: refund mechanism`, `# Design choice: goal does not change`. Use prefixes such as `Feature:`, `Design choice:`, `Design decision:`, `Failure mode:`, `Enforce:`, `Define:`. Optional subtitle on the line right under the title ("Scaffolding first", "Keep these in mind", "Classic diagram", "Reviewing what was learned.").
- One idea per slide. Split a long topic into several slides with a repeated title and a qualifier (`# Gas` → `# Gas reflections` → `# Gas **price** reflections`).
- Roughly 3 to 8 bullets per slide. No paragraphs of prose on a slide.

## Bullets and emphasis
- Reveal content progressively. Wrap bullet lists in `<v-clicks>`; use `depth="2"` or `depth="3"` when there are nested lists. Use `<v-click>` for a single block, `at="N"` to resume numbering after a magic-move, and `clicks: N` in frontmatter when `v-if="$clicks >= N"` is used.
- Bold the key term at the start of a bullet, then an em-dash (` — `) and a short gloss: `- **Avalanche** — the tiniest change to the input scrambles the output completely.`
- Inline code with backticks for identifiers, functions, commands, opcodes, values: `` `msg.sender` ``, `` `forge build` ``, `` `uint256` ``.
- Italics for the gloss on a tool or a sharp remark: `- **`anvil`** — a local Ethereum node. *Your own disposable chain.*`
- Strikethrough (`~~x~~`) to show the wrong or rejected option next to the right one: "anyone can ~~modify~~ **read** it", "~~Trusting the sender~~."
- Arrows for causality or direction: `→`, `↗`, `↘`, `->`. "Congestion? → price ↗. Free space? → price ↘."
- Emoji sparingly, at the end of a line, as a visual tag: 🔁 ⛽ 🏷 💰 ⚖ 👍 😅 🙃 🪜 🤔 🙅♂. One per bullet at most; many bullets have none.
- Concrete numbers, names and links in place of vague claims. Link to the primary reference inline (`[gas limit](https://...)`, `[cheat codes](https://...)`).
- Mention cross-lesson links as `(→ Lesson 6)`.
- Warnings use a red div: `<div class="mt-6 text-red-500">…**bold warning**</div>`. Large short codes (pastebin IDs) use `<span class="text-3xl">`.
- Use `<br/>` inside a bullet only for a short follow-on line. Use `<span v-if="$clicks==N">` to reveal inline detail on a specific click.

## Code and diagrams
- Build code incrementally with ` ````md magic-move ` blocks. Each step adds or changes one thing (a keyword, a type, `public`, a parameter), so the audience watches the contract grow. Name the file in the block header when useful: ` ````md magic-move [Escrow.sol] `.
- Pair the magic-move with a `<v-clicks at="N">` list whose bullets explain each step, in order.
- Show shell sessions in `bash` blocks, with output elided by `...` and an inline `# comment` for what to notice.
- Use `solidity` for contracts, with short inline `//` comments naming the idea (`// state, lives on-chain`, `// write → transaction → gas`).
- Use `mermaid` for small flow diagrams (`flowchart LR` / `TB`), minimal labels.
- Math with `$...$`. Folder layouts use the `tree` format with `# comment` columns.
- Embeds: `layout: full` with `<Youtube id="..." width="100%" height="100%" />`; `layout: iframe` for live pages.
- Offer a fallback for anything the audience must copy: a pastebin link plus its ID in large text, and the full snippet in a speaker note "in case lost".
- Use real tooling output (hashes, `anvil` accounts, gas reports) rather than invented placeholders.

## Speaker notes
Every content slide gets an HTML comment block at its end (`<!-- ... -->`). It is the script for the speaker and is much longer than the slide.
- One bullet per spoken point, each a short line starting with `- `. Nested bullets for sub-points.
- Written in first person, conversational, as spoken: "I am not an expert on this.", "Shout the answer.", "That's what gets passed around the network."
- Mark when to reveal with `[click]` and jump with `[click:N]` (matching `v-clicks` numbering), in the order of the slide.
- Add the "why it matters" that the slide leaves out: intuition, history, pitfalls, trade-offs, questions to ask the room ("Who wants to guess the hash?", "Will the goal change?", "What does a hover tell you about visibility?").
- Give live-demo cues ("Show Etherscan fields, quick explanation.") and audience prompts (shows of hands).
- Keep to-do reminders and uncertainty honest and plain ("Not sure how long the fundamentals will take. We'll adjust as we go.").
- Slides that are self-explanatory may have an empty `<!-- -->` or none. Never fill notes with filler.

## Do not
- Do not write long sentences or paragraphs on slides.
- Do not use corporate or hype language, or lists of adjectives.
- Do not explain everything on the slide. Leave it for the notes and the talk.
- Do not dump a full contract on one slide. Build it.
- Do not drop the reveal structure: a content slide with no clicks is the exception.
- Do not add a summary slide that repeats the lesson at length. The recap is a short bullet list ("Putting it together").
