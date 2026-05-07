# Troubleshooting

Most OpenAI-compatible endpoint failures come from one of five places: base URL, key, region, model name, or unsupported feature.

## Fast diagnosis table

| Symptom | Likely cause | Check |
| --- | --- | --- |
| `401 Unauthorized` | Wrong key, expired key, key for another region or endpoint | Recreate key, verify account/project, remove invisible whitespace. |
| `403 Forbidden` | Account lacks model access or region permission | Check provider dashboard and model access controls. |
| `404 Not Found` | Missing `/v1`, wrong path, or wrong model string | Compare base URL and model name with current docs. |
| `429 Too Many Requests` | Rate limit, quota, or account balance issue | Back off, inspect headers, check dashboard. |
| Timeout | Slow upstream, overloaded gateway, network route issue | Add timeout, test direct provider, test from another region. |
| Streaming starts then breaks | Gateway/proxy buffering or incompatible streaming format | Test non-streaming request and inspect raw event stream. |
| Tool calls missing | Endpoint does not support OpenAI-style tool calls | Run a dedicated tool-call test before deployment. |
| JSON invalid | Model or gateway does not enforce JSON/schema mode | Add repair logic or use a model with verified structured output support. |

## Base URL checklist

- Does the SDK expect `base_url` or `baseURL`?
- Does the provider require the `/v1` suffix?
- Are you mixing a China-region key with an international base URL, or the reverse?
- Is a corporate proxy rewriting headers or blocking streaming?
- Did a gateway give you a project-specific path rather than a root API path?

## Model name checklist

- Is the model ID copied from the provider's current docs or dashboard?
- Is the gateway using an alias that differs from the upstream model ID?
- Has the provider deprecated or renamed the model?
- Does the selected model support the endpoint surface you are calling?

## Request-shape checklist

Try the smallest request first:

```json
{
  "model": "replace-with-model",
  "messages": [
    { "role": "user", "content": "Reply with ready." }
  ],
  "max_tokens": 10
}
```

Then add features one at a time:

- Streaming.
- System message.
- Temperature and sampling options.
- Tool calls.
- JSON or schema mode.
- Long context.
- Vision or file input.

## When using a third-party gateway

Ask for or verify:

- Current OpenAI-compatible base URL.
- Required auth header format.
- Model list endpoint behavior.
- Upstream model provenance.
- Whether aliases can change without notice.
- Error-code mapping.
- Data retention and logging policy.

If the gateway cannot answer these questions, avoid sending sensitive data and keep the integration experimental.
