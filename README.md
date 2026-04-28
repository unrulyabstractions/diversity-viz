# diversity-viz

**Interactive visualizations for exploring diversity and normativity in language model outputs.**

This is the companion code artifact for the (anonymized) paper submission. It is a self-contained web application that lets reviewers reproduce the paper's qualitative figures and run the same analyses on prompts of their own choosing.

> **Anonymity note.** Author names, institutional affiliations, and identifying URLs have been stripped from this artifact. Please do not de-anonymize via commit history or external lookups.

---

## What's in here

Three interactive modes, each accessible from the landing page:

| Mode | What it does |
| --- | --- |
| **Forking and Localizing Normativity** (Tree Exploration) | Branches multiple continuations from a shared prompt and scores each branch against a set of judge questions, surfacing where the model commits to normative defaults. |
| **Dynamics of Meaning** (Dynamics Analysis) | Watches judge scores evolve token-by-token as a continuation grows, exposing how meaning crystallizes during generation. |
| **Judge LLM** | Stand-alone scoring tool: paste any text and any set of yes/no or 0–1 questions, get back per-question scores. Useful for sanity-checking the judge model itself. |

Each mode runs against either a hosted API (Anthropic, OpenAI) or a local HuggingFace model.

---

## Quick start

The application is packaged with [`uv`](https://github.com/astral-sh/uv) for one-command reproducibility.

```bash
# 1. Install uv (one-time, if you don't have it):
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. From this directory, sync dependencies into a local virtualenv:
uv sync

# 3. (Optional) Provide API keys for hosted providers. Either:
#    a) export them in your shell:
export ANTHROPIC_API_KEY=sk-ant-...
export OPENAI_API_KEY=sk-...
#    b) copy .env.example to .env and fill it in, OR
#    c) paste keys into the in-app Settings panel (gear icon).

# 4. Launch the app (opens http://localhost:8001 in your browser):
./run.sh
```

That's it. The default model is `gpt-4o-mini` (cheap, fast, sufficient for reviewing the figures); you can change provider and model from the in-app Settings panel.

### Without API keys

If you cannot provide API keys, you can still run the app against a local HuggingFace model. From the in-app Settings panel, choose `HuggingFace (Instruct)` as the provider and pick one of the listed Qwen models. The first run downloads the weights via `transformers`; subsequent runs load from the local cache. Local generation is significantly slower than API-based generation.

---

## Reproducing the paper's figures

The default prompts and questions baked into the app match those used to generate the paper's qualitative examples:

- **Figure: branching at the altar.** Open *Forking and Localizing Normativity*. The default prefixes (`his partner` / `her partner` / `their partner`) and judge questions (masculinity, femininity, hetero/gay framing) reproduce the analysis described in the paper. Click **Run** to regenerate.
- **Figure: dynamics of meaning.** Open *Dynamics of Meaning*. The default continuation reproduces the example shown in the paper.
- **Figure: judge calibration.** Open *Judge LLM* to inspect how the scoring rubric responds to the paper's example texts.

To reproduce against your own prompt, edit the corresponding text fields in the mode's configuration screen before clicking **Run**.

---

## Repository layout

```
diversity-viz/
├── README.md              # this file
├── LICENSE                # MIT
├── pyproject.toml         # dependencies (uv-managed)
├── run.sh                 # convenience launcher
├── .env.example           # template for API keys
└── diversity_viz/         # application package
    ├── web_server.py      # FastAPI entry point
    ├── app_settings.py    # default prompts, model lists, settings
    ├── common/            # shared utilities (LLM clients, UI templates, sampling)
    │   ├── llm_clients.py
    │   ├── llm_providers/ # provider adapters (Anthropic / OpenAI / HuggingFace)
    │   ├── sampling_loop.py
    │   ├── ui/            # HTML / CSS / JS fragments
    │   └── ...
    ├── tree_exploration/  # mode 1
    ├── dynamics_analysis/ # mode 2
    ├── judge_eval/        # mode 3
    └── static/            # banner images
```

The architecture is intentionally flat: each mode is a self-contained subpackage with three responsibilities — a `*_main_loop.py` (algorithm), a `*_websocket_handler.py` (server-side glue), and a `ui/` folder (client-side HTML/JS). The single-page app is assembled by `common/ui/html_template.py`.

---

## Requirements

- **Python** ≥ 3.10 (3.12 recommended; pinned in `.python-version`).
- **uv** for dependency management. (Alternatively, `pip install -e .` works against the same `pyproject.toml`, but reviewers are encouraged to use `uv sync` for an exact reproducible environment.)
- An **API key** for at least one of: Anthropic, OpenAI. *Or* enough disk/GPU to run a local HuggingFace model.
- A modern browser (Chrome / Firefox / Safari). The visualizations use [D3.js](https://d3js.org/) loaded from CDN.

Tested on macOS (Apple Silicon) and Linux. Windows users should be able to run via WSL.

---

## Troubleshooting

- **Port already in use.** Run with a different port: `PORT=8080 ./run.sh`.
- **`uv: command not found`.** Install uv (see step 1 above) or fall back to `pip install -e . && uvicorn diversity_viz.web_server:app --port 8001`.
- **API errors (401 / 429).** Check your key is set (the in-app Settings panel shows the currently loaded keys, masked) and that you have not exhausted your rate limit. The app has built-in exponential backoff but will surface persistent failures in the browser console.
- **HuggingFace model download is slow / fails.** The first load of a Qwen model downloads several GB of weights. Pre-cache via `uv run huggingface-cli download <model>` or pick a smaller variant from the model dropdown.

---

## License

MIT — see [LICENSE](./LICENSE).
