# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A research repository exploring browser-native Small Language Models (SLMs) — local inference via WebGPU, no server, no API keys. The only artifact is `multi_model_agent_5.html`: a self-contained single-page app that loads an SLM in the browser and uses it to explain compiler errors as structured JSON annotations rendered inline against the code.

## Running

There is **no build, lint, or test tooling** — it is one static HTML file with no dependencies installed locally.

- Open `multi_model_agent_5.html` in a WebGPU-capable browser (recent Chrome or Edge). Opening via `file://` works.
- WebLLM is imported from a CDN (`https://esm.run/@mlc-ai/web-llm`), so an internet connection is required on first load — both for the library and to download the selected model's weights (cached by the browser afterward).
- Usage in-app: pick a model → **Load Model** (downloads weights, shows progress) → paste code + error or pick a sample → **Analyze**. **Run All Samples** runs every built-in sample sequentially and reports per-sample latency — this is the benchmark harness for comparing models.

## Architecture (single file, all in the `<script type="module">` block)

- **One engine, model swapping.** A single `webllm.MLCEngine` is created once; switching models calls `engine.reload(model)` rather than constructing a new engine. `loadedModel` tracks what is actually usable right now.
- **Prompt engineering for small models** (`buildPrompt`). Small models are coaxed into reliable JSON by: numbering code lines in the prompt (so the model copies a correct `line_number` instead of guessing), giving one worked one-shot example, and ending the prompt with `JSON:` to prime the response. The agreed schema is `{"annotations":[{"line_number","issue_type","comment"}]}`.
- **Robust JSON recovery** (`extractJson` → `repairTruncatedJson`). Model output is treated as untrusted text: code-fence markers are stripped, parsing starts at the first `{`, and if the output was truncated (ran out of tokens) the repairer trims to the last complete `}`, drops a dangling comma, and closes any still-open brackets — keeping every complete annotation and discarding the half-written one. Parse failures fall back to showing raw output, never crash.
- **Deliberately no guided decoding.** `analyzeOne` intentionally does NOT pass `response_format: {type: "json_object"}` — in the current WebLLM build it routes into the native grammar compiler and can throw a WASM binding error on some models. The prompt + `extractJson` handle JSON shaping instead. Sampling uses low `temperature: 0.1` and `max_tokens: 1024` to keep JSON well-formed and avoid cut-off.
- **XSS-safe rendering** (`renderAnnotations`, `makeAnnotation`). All model-produced text is inserted via `textContent`, never `innerHTML`, so model output is displayed as text and never executed. `issue_type` maps to a fixed set (`syntax`, `logic`, `runtime`, `type`, `style`) for consistent tag colors; unknown types still render.

## Conventions

- Keep everything in the one HTML file — styles, samples, and logic are intentionally co-located; there is no module/bundler setup to add to.
- The model `<option>` values are exact WebLLM model IDs (e.g. `Qwen2.5-0.5B-Instruct-q4f16_1-MLC`); they must match what the WebLLM build supports.
- Files are named `multi_model_agent_<n>.html` — this is iteration 5. New experiments tend to be new numbered files rather than edits in place.
