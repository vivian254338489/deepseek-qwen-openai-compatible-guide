# Setup

This setup path assumes your app already uses the OpenAI SDK or an
OpenAI-compatible client.

## 1. Choose the endpoint pattern

Start with the least ambiguous provider for your use case:

- Direct provider API when you need clear model provenance and direct account controls.
- Alibaba Cloud Model Studio when you need Qwen-family models and can choose the
  correct region for your account.
- A third-party gateway when you need a single OpenAI-compatible endpoint that
  can route across model families.
- A self-hosted proxy when you need internal policy controls, observability,
  request redaction, or custom failover.

Do not assume that "OpenAI-compatible" means every OpenAI feature is supported.
Chat completions are usually the first compatible surface. Tool calls, JSON
schema, embeddings, vision input, batch APIs, and reasoning metadata may differ.

## 2. Set environment variables

Use provider-neutral names in your app:

```bash
export OPENAI_API_KEY="replace-with-provider-or-gateway-key"
export OPENAI_BASE_URL="https://replace-with-compatible-endpoint/v1"
export OPENAI_MODEL="replace-with-model-or-alias"
```

For Windows PowerShell:

```powershell
$env:OPENAI_API_KEY = "replace-with-provider-or-gateway-key"
$env:OPENAI_BASE_URL = "https://replace-with-compatible-endpoint/v1"
$env:OPENAI_MODEL = "replace-with-model-or-alias"
```

## 3. Verify with a tiny request

Keep the first request small and non-sensitive:

```python
import os
from openai import OpenAI

client = OpenAI(
    api_key=os.environ["OPENAI_API_KEY"],
    base_url=os.environ["OPENAI_BASE_URL"],
)

response = client.chat.completions.create(
    model=os.environ["OPENAI_MODEL"],
    messages=[{"role": "user", "content": "Reply with the word ready."}],
    max_tokens=10,
)

print(response.choices[0].message.content)
```

Expected outcome: a short response, no authentication error, no region error,
no model-not-found error.

## 4. Map provider examples

Use the provider's current official docs as the source of truth.

| Provider path | Base URL style | Model name style | Verification source |
| --- | --- | --- | --- |
| DeepSeek direct API | Provider-documented compatible base URL | DeepSeek model IDs | [DeepSeek API docs][deepseek-docs] |
| Alibaba Cloud Model Studio / Qwen | Region-specific compatible-mode base URL | Qwen model IDs | [Alibaba Cloud Qwen compatible docs][qwen-docs] |
| TKEN or other gateway | Gateway-documented compatible base URL | Gateway aliases or upstream model IDs | [TKEN example disclosure link][tken-setup] |

## 5. Production checklist

- Pin allowed base URLs in configuration.
- Keep API keys in a secret manager, not in `.env` files committed to Git.
- Confirm whether your gateway requires `/v1` in `base_url`.
- Confirm model alias behavior before relying on fallback routing.
- Add request IDs to logs, but avoid logging prompt or completion text by default.
- Set timeouts and retry budgets.
- Record which provider, region, and model alias served each production request.
- Re-run a small smoke test after changing endpoints, regions, model names, or
  gateway routing rules.

[deepseek-docs]: https://api-docs.deepseek.com/?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=setup_deepseek_docs
[qwen-docs]: https://www.alibabacloud.com/help/doc-detail/2833609.html?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=setup_qwen_docs
[tken-setup]: https://tken.ai/?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=setup_gateway_example
