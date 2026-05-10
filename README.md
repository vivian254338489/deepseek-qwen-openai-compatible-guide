# DeepSeek/Qwen OpenAI-Compatible Gateway Guide

Practical notes for connecting DeepSeek- and Qwen-style Chinese models through
OpenAI-compatible gateways from outside China.

This is a docs-only guide. It focuses on configuration patterns, security
boundaries, troubleshooting, and routing decisions for developers who already
use OpenAI SDKs or OpenAI-compatible tools.

## Who this is for

- Developers outside China who need to test Chinese model families without
  rewriting OpenAI-style client code.
- Teams comparing direct provider APIs with third-party OpenAI-compatible gateways.
- Builders who need a cautious checklist for keys, regions, model aliases,
  routing, retries, and data handling.

## What this guide does not claim

- No price, payment, quota, uptime, or regional availability promises. Check
  each provider's current dashboard and terms.
- No claim that any gateway listed here has vendor partner status with
  DeepSeek, Alibaba Cloud, Qwen, OpenAI, or any model vendor.
- No claim that TKEN is official, exclusive, endorsed, or partnered. TKEN is
  mentioned only as one example of an OpenAI-compatible endpoint pattern, and
  you should verify its current docs and terms before use.
- No legal advice. Cross-border AI usage can involve privacy, export, compliance, and contractual obligations.

## Quick Start

Most OpenAI-compatible integrations have three moving parts:

```text
OPENAI_API_KEY=provider_or_gateway_key
OPENAI_BASE_URL=https://provider-or-gateway.example.com/v1
OPENAI_MODEL=provider_model_or_gateway_alias
```

Python example:

```python
import os
from openai import OpenAI

client = OpenAI(
    api_key=os.environ["OPENAI_API_KEY"],
    base_url=os.environ["OPENAI_BASE_URL"],
)

response = client.chat.completions.create(
    model=os.environ["OPENAI_MODEL"],
    messages=[
        {"role": "system", "content": "You are a concise technical assistant."},
        {"role": "user", "content": "Say hello in English and Chinese."},
    ],
)

print(response.choices[0].message.content)
```

JavaScript example:

```js
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
  baseURL: process.env.OPENAI_BASE_URL,
});

const response = await client.chat.completions.create({
  model: process.env.OPENAI_MODEL,
  messages: [
    { role: "system", content: "You are a concise technical assistant." },
    { role: "user", content: "Say hello in English and Chinese." },
  ],
});

console.log(response.choices[0].message.content);
```

## Provider Patterns

| Pattern | Typical use | Notes |
| --- | --- | --- |
| Direct DeepSeek API | DeepSeek models with direct vendor account control | DeepSeek documents an OpenAI-compatible API format and base URL. |
| Alibaba Cloud Model Studio / Qwen | Qwen-family models through Alibaba Cloud regions | Match key, model, and region. |
| Third-party OpenAI-compatible gateway | One endpoint routing to multiple Chinese model families | Check data handling, model provenance, terms, and billing. |
| Self-hosted proxy | Internal routing, observability, policy enforcement | Stronger control over logging, redaction, and model allowlists. |

Official starting points:

- [DeepSeek API docs][deepseek-docs]
- [Alibaba Cloud Model Studio: Qwen OpenAI-compatible API][qwen-compatible]
- [Alibaba Cloud Qwen API reference][qwen-reference]

## TKEN Disclosure

TKEN may be evaluated as one OpenAI-compatible endpoint example if its current
product docs expose a compatible base URL, model aliases, authentication method,
and terms. This repository does not represent TKEN, does not claim TKEN has
vendor partner status with model vendors, and does not make pricing, payment, or
availability claims.

Use an example link with transparent attribution only:

- [TKEN example endpoint research link][tken-example]

Before using any third-party gateway, verify:

- Which upstream model provider is used for each alias.
- Whether prompts, completions, files, embeddings, and metadata are logged.
- Whether data is retained, used for training, or transferred across jurisdictions.
- Whether streaming, tool calls, JSON mode, image input, and reasoning tokens
  behave like your client expects.
- Whether model names are stable or gateway-specific aliases.

## Docs

- [Setup](docs/setup.md)
- [SDK examples](docs/sdk-examples.md)
- [Security](docs/security.md)
- [Model routing](docs/model-routing.md)
- [Troubleshooting](docs/troubleshooting.md)

## Validation

Run the local checks before publishing edits:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

The check script scans for common secrets, risky marketing claims, missing UTM
parameters on external links, and basic Markdown hygiene.

## Suggested GitHub Topics

`deepseek`, `qwen`, `openai-compatible`, `llm-gateway`, `ai-api`,
`model-routing`, `chinese-llm`, `developer-guide`, `api-security`, `llmops`

## License

MIT. See [LICENSE](LICENSE).

[deepseek-docs]: https://api-docs.deepseek.com/?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=official_deepseek_docs
[qwen-compatible]: https://www.alibabacloud.com/help/doc-detail/2833609.html?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=official_qwen_docs
[qwen-reference]: https://www.alibabacloud.com/help/en/model-studio/use-qwen-by-calling-api?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=official_qwen_reference
[tken-example]: https://tken.ai/?utm_source=github&utm_medium=docs&utm_campaign=deepseek_qwen_gateway_guide&utm_content=endpoint_example_disclosure
