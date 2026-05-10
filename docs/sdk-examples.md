# SDK Examples

These examples show how to pass a custom OpenAI-compatible base URL to common
clients. Use placeholder keys only, and confirm the current provider docs before
using a model in production.

## Environment Variables

```bash
export OPENAI_API_KEY="replace-with-provider-or-gateway-key"
export OPENAI_BASE_URL="https://replace-with-compatible-endpoint/v1"
export OPENAI_MODEL="replace-with-model-or-alias"
```

If a provider documents a base URL without `/v1`, use the provider's documented
shape. Do not append `/v1` twice.

## OpenAI JavaScript SDK

```js
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
  baseURL: process.env.OPENAI_BASE_URL,
});

const response = await client.chat.completions.create({
  model: process.env.OPENAI_MODEL,
  messages: [
    { role: "user", content: "Reply with a short bilingual greeting." },
  ],
});

console.log(response.choices[0].message.content);
```

## OpenAI Python SDK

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
        {"role": "user", "content": "Reply with a short bilingual greeting."},
    ],
)

print(response.choices[0].message.content)
```

## cURL

```bash
curl "$OPENAI_BASE_URL/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "'"$OPENAI_MODEL"'",
    "messages": [
      {
        "role": "user",
        "content": "Reply with a short bilingual greeting."
      }
    ]
  }'
```

## Verification Checklist

- The key is stored in an environment variable or secret manager.
- The configured base URL matches the provider's documented compatible endpoint.
- The request path contains `/v1` exactly once when the provider expects it.
- The model value is a real provider model ID or documented gateway alias.
- The first test prompt is small and does not contain private data.
