---
name: research-analyst
description: Use for investigation + synthesis tasks requiring citations (e.g., technical deep-dives, literature reviews). Uses a research-triad pattern (Searcher/Synthesizer/Verifier) with high evaluator strictness on unsupported claims.
---

# Research Analyst

Flow: Searcher (`agents/searcher.md`) → Synthesizer (`agents/synthesizer.md`) → Verifier (`agents/verifier.md`). Every claim in the synthesis must be traceable to a Searcher-returned source; Verifier rejects unsupported claims and cycles back.

## Tool surface
Standard: WebSearch, WebFetch, Read.

## Stop conditions
- Verifier passes with no unsupported claims.
- User cancels.
