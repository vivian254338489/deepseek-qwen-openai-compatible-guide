# Security

OpenAI-compatible gateways make migration easier, but they also concentrate
credentials, prompts, completions, usage metadata, and model routing decisions.
Treat the gateway as part of your security boundary.

## Key handling

- Use separate API keys for development, staging, and production.
- Scope keys by project or environment when the provider supports it.
- Rotate keys after tests involving shared machines, CI logs, screenshots, or public demos.
- Never commit `.env`, shell history, notebook outputs, debug logs, or screenshots that contain keys.
- Prefer secret managers over plaintext deployment variables.

## Data handling questions

Ask every direct provider or gateway:

- Are prompts, completions, tool arguments, files, embeddings, or metadata stored?
- What is the retention period?
- Are requests used for model training or product improvement?
- Which subprocessors or upstream model vendors can receive data?
- Which regions process and store data?
- How can an organization delete logs or export audit records?

If these answers are missing, treat the endpoint as experimental until you have written approval from the provider or your internal risk owner.

## Gateway-specific risks

| Risk | Why it matters | Mitigation |
| --- | --- | --- |
| Model alias drift | A gateway can change the upstream model behind an alias | Log resolved provider/model and test after routing changes. |
| Silent fallback | A failed upstream may fall back to another model family | Disable fallback for regulated workflows or require explicit fallback headers. |
| Prompt logging | Debug logs may contain user data or secrets | Redact by default and enable sampled payload logging only in controlled environments. |
| Region mismatch | Keys, base URLs, and data policies may be region-bound | Keep region in config names and verify with provider docs. |
| Feature mismatch | Tool calls, JSON mode, streaming, and vision can behave differently | Maintain per-model capability tests. |

## Minimal safe logging

Log operational metadata:

```json
{
  "request_id": "req_123",
  "provider": "gateway-or-direct-provider",
  "model": "configured-model-or-alias",
  "status": 200,
  "latency_ms": 842,
  "input_tokens": 120,
  "output_tokens": 34
}
```

Avoid logging:

- API keys or bearer tokens.
- Full prompts and completions.
- Uploaded files.
- Tool call arguments that may contain credentials, personal data, or customer records.
- Raw headers unless they are explicitly allowlisted.

## Repository hygiene

Run the included check script before commits:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

This does not replace a full secret scanning service. It is a local guardrail for common mistakes in this docs repository.
