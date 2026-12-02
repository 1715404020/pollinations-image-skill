---
name: pollinations-image
description: Generate images with Pollinations models — no API key required. Use when an agent needs to create, edit, or iterate on images (illustrations, icons, thumbnails, concept art, UI mockups) through a REST endpoint. Covers the OpenAI-compatible /v1/images/generations and /v1/images/edits routes on gen.pollinations.ai, model selection, size/seed/negative-prompt parameters, and error handling.
---

# pollinations-image — image generation for agents

Generate images through Pollinations with one REST call. Image generation can run
**keyless** (no `Authorization` header needed), so an agent can produce images
immediately without any login or key setup — though some deployments of
gen.pollinations.ai now return `401` for keyless calls from datacenter IPs, so
send a key when keyless fails (see [Authentication](#authentication-optional)).

Base URL: `https://gen.pollinations.ai`

## Generate an image

`POST /v1/images/generations` — OpenAI-compatible request:

```bash
curl -s https://gen.pollinations.ai/v1/images/generations \
  -H "Content-Type: application/json" \
  -d '{
    "model": "flux",
    "prompt": "a red circle on a white background",
    "size": "1024x1024",
    "seed": 42
  }'
```

Response (JSON):

```json
{ "data": [{ "b64_json": "iVBORw0KGgo..." }] }
```

Decode `data[0].b64_json` as a PNG. Set `"response_format": "url"` if you
prefer a hosted URL over base64.

### Parameters

| Parameter      | Meaning                                                        |
| -------------- | -------------------------------------------------------------- |
| `model`        | One of the image models below. Defaults to `flux`.             |
| `prompt`       | The image description. Be specific: subject, style, lighting.  |
| `size`         | `WIDTHxHEIGHT` (e.g. `1024x1024`, `1536x864`). Min 16px/side.  |
| `seed`         | Same seed + prompt = same image. Use for reproducible runs.    |
| `negative_prompt` | What to keep out of the image.                             |
| `n`            | Number of images (default 1).                                 |
| `response_format` | `b64_json` (default) or `url`.                              |

### Models

- `flux` — fast, free, good general-purpose default (Black Forest Labs flux.1).
- `openai/gpt-image-1-mini`, `openai/gpt-image-1.5`, `openai/gpt-image-2` — OpenAI image models.
- `bytedance/seedream-4.5`, `bytedance/seedream-5.0-lite`, `bytedance/seedream-5.0-pro` — ByteDance models, strong at photorealism.
- Full list: `GET https://gen.pollinations.ai/v1/models` (filter `modalities`).

## Edit an image

`POST /v1/images/edits` — multipart/form-data with an `image` file field plus
`prompt`, `model`, `size`:

```bash
curl -s https://gen.pollinations.ai/v1/images/edits \
  -F image=@input.png \
  -F prompt="make the background neon green" \
  -F model=flux \
  -F size=1024x1024
```

## Keyless one-liner

For quick generation without JSON, the legacy keyless GET route also works:

```
GET https://gen.pollinations.ai/image/{url-encoded prompt}
```

It returns an image directly (Content-Type: image/png). Prefer the JSON
endpoint when you need seeds or base64 in code.

## Authentication (optional)

Keyless generation is rate-limited per IP. Pass an API key to raise limits
and enable paid models:

```
Authorization: Bearer $POLLINATIONS_API_KEY
```

Keys are created at enter.pollinations.ai/keys. The same key works for text,
audio and video models on the same host.

## Error handling

| Status | Meaning                                            |
| ------ | -------------------------------------------------- |
| 400    | Bad request — check `model`/`size`/`prompt` fields |
| 401    | Invalid or missing API key (only when sending one) |
| 402    | Insufficient balance — top up or use keyless       |
| 429    | Rate limit — back off and retry, or authenticate   |
| 5xx    | Upstream model failure — retry with another model  |

## Tips

- Iterate: keep the seed fixed while tuning the prompt, then vary the seed for
  alternatives.
- Long prompts work better than short ones; include style references
  ("flat vector illustration", "low-angle cinematic").
- For UI work, generate at the final aspect ratio, not square.
