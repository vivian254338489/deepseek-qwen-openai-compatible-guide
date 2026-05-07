# Model Routing

Routing is the decision layer between your application and a direct provider, third-party gateway, or self-hosted proxy.

## Start with a routing inventory

Create a simple table for each environment:

| Workload | Default model | Backup model | Endpoint | Region | Sensitive data allowed | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| Support chat | TBD | TBD | Direct or gateway | TBD | No | Small context, low risk. |
| Code assistant | TBD | TBD | Direct or gateway | TBD | Maybe | Watch license, secrets, and repo data. |
| Summarization | TBD | TBD | Direct or gateway | TBD | Depends | Strong redaction recommended. |
| Agent tool use | TBD | TBD | Direct or gateway | TBD | Depends | Verify tool-call compatibility. |

## Routing strategies

### Explicit model selection

Use this for production:

```text
user_workload -> configured_model_id -> configured_base_url
```

Benefits:

- Easier audit trail.
- Fewer surprise model changes.
- Cleaner incident response.

Tradeoff: you need to update config when providers change model IDs.

### Gateway aliases

Use this for experiments or lower-risk workloads:

```text
user_workload -> gateway_alias -> gateway chooses upstream
```

Benefits:

- Fast testing.
- One endpoint for several model families.
- Easier failover if the gateway exposes clear controls.

Tradeoff: model provenance and capability behavior can be less obvious.

### Self-hosted routing proxy

Use this when you need strict controls:

```text
app -> internal proxy -> direct provider or approved gateway
```

Benefits:

- Central policy enforcement.
- Redaction before requests leave your network.
- Consistent observability and budget limits.

Tradeoff: you own the operational complexity.

## Capability matrix

Before routing traffic, test each model and endpoint for:

- Chat completions.
- Streaming.
- Tool/function calls.
- JSON output mode or schema-constrained output.
- Vision input.
- Embeddings.
- Context window behavior.
- Rate-limit headers.
- Error code consistency.
- Token usage accounting.

Do not infer capability from the model family name. Test the exact base URL, account, region, and model string you will deploy.

## Failover rules

Keep failover boring:

- Fail closed for regulated or sensitive workloads.
- Fail over only to models approved for the same data class.
- Preserve the original request ID across retries.
- Cap retries to prevent runaway cost or duplicate side effects.
- Do not retry tool calls with side effects unless your tool layer is idempotent.

## Suggested config shape

```json
{
  "chat_default": {
    "base_url_env": "OPENAI_BASE_URL",
    "api_key_env": "OPENAI_API_KEY",
    "model_env": "OPENAI_MODEL",
    "timeout_ms": 30000,
    "max_retries": 2,
    "allow_sensitive_data": false
  }
}
```
