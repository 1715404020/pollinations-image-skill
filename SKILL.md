---
name: pollinations-image
description: Generate images with Pollinations models — no API key required. Use when an agent needs to create, edit, or iterate on images (illustrations, icons, thumbnails, concept art, UI mockups) through a REST endpoint. Covers the OpenAI-compatible /v1/images/generations and /v1/images/edits routes on gen.pollinations.ai, model selection, size/seed/negative-prompt parameters, and error handling.
---

# pollinations-image — image generation for agents

Generate images through Pollinations with one REST call. Image generation can run
**keyless** (no `Authorization` header needed), so an agent can produce images
immediately without any login or key setup. For anything beyond prototyping,
authenticate: either an app-owned server-side key, or Pollinations sign-in so
each user spends their own balance (see [Authentication](#authentication)).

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

## Authentication

Three ways to authenticate, in order of setup cost. Keyless needs nothing;
the other two get you higher limits, paid models, and per-user billing.

### 1. Keyless (default)

No header at all. Rate-limited per IP. Fine for prototyping and for agents that
cannot hold a secret. Some deployments answer keyless calls from shared or
datacenter IPs with `401` — fall through to option 2 or 3 when that happens.

### 2. Server-side key (single-tenant apps)

When one deployment owns the billing, keep one secret key on the server and
never ship it to a client:

```bash
export POLLINATIONS_API_KEY="sk_..."
curl -s https://gen.pollinations.ai/v1/images/generations \
  -H "Authorization: Bearer $POLLINATIONS_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "flux", "prompt": "a red circle"}'
```

Create the key at [enter.pollinations.ai/keys](https://enter.pollinations.ai/keys).
Read it from the environment; never commit it or expose it to the browser.

### 3. Pollinations sign-in (multi-tenant apps — users pay with their own Pollen)

When each end user should spend their own balance, do not share one server key.
Run the **Pollinations Pay** OAuth flow (BYOP) and call the API with the
short-lived, scoped `sk_` key the user authorized.

**Why an App Key matters**: register a publishable App Key (`pk_...`) at
[enter.pollinations.ai/keys](https://enter.pollinations.ai/keys). It is the
OAuth `client_id`, puts your app's name on the consent screen, and attributes
traffic to your account. A `pk_` sent as a bearer token is **not** a credential
and returns `401` — it only identifies the app.

**Web / browser apps — authorization code + PKCE (S256)**:

```text
1. Generate a PKCE verifier + S256 challenge, store the verifier.
2. Redirect the user to:
   https://enter.pollinations.ai/authorize
     ?response_type=code
     &client_id=pk_yourkey
     &redirect_uri=https://myapp.com/callback
     &scope=profile%20usage
     &models=image
     &budget=5
     &expiry=7
     &state=random-csrf-token
     &code_challenge=BASE64URL_SHA256_VERIFIER
     &code_challenge_method=S256
3. User consents and returns to:
   https://myapp.com/callback?code=oauth_code&state=random-csrf-token
4. Verify `state`, then exchange the single-use code (10 min TTL):
```

```bash
curl -X POST https://enter.pollinations.ai/api/oauth/token \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -d 'grant_type=authorization_code' \
  -d 'code=oauth_code' \
  -d 'client_id=pk_yourkey' \
  -d 'redirect_uri=https://myapp.com/callback' \
  -d 'code_verifier=YOUR_PKCE_VERIFIER'
# → {"access_token":"sk_...","token_type":"bearer","expires_in":604800,"scope":"profile usage"}
```

The response `access_token` is an ordinary `sk_` key, scoped to the budget,
expiry and models the user approved. Send it as `Authorization: Bearer` on every
generation call. There are **no refresh tokens** — re-run the flow when it
expires. Revocation is immediate.

**CLI / headless agents — device flow (RFC 8628)**: no redirect URI needed, so
it works where a browser callback cannot reach:

```bash
# 1. Ask for a device + user code
curl -X POST https://enter.pollinations.ai/api/oauth/device_authorization \
  -d 'client_id=pk_yourkey' -d 'scope=profile usage'
# → device_code, user_code, verification_uri, interval, expires_in

# 2. Tell the user to open verification_uri and enter user_code.
# 3. Poll until approved:
curl -X POST https://enter.pollinations.ai/api/oauth/token \
  -d 'grant_type=urn:ietf:params:oauth:grant-type:device_code' \
  -d 'device_code=DEVICE_CODE' \
  -d 'client_id=pk_yourkey'
# → access_token once the user approves; authorization_pending until then
```

Discovery metadata (endpoints, supported scopes and grant types) is at
`https://enter.pollinations.ai/.well-known/oauth-authorization-server`.

Scopes: `profile` (name + email), `usage` (balance and usage). Generation needs
no scope — the approved budget and expiry are what limit spending. `keys`
(account admin) is only offered in the device flow and on loopback redirects.

### Which one to pick

| Your situation | Use |
| -------------- | --- |
| Prototyping, one-off script, agent with no secret store | keyless |
| One deployment, you pay, server can hold a secret | server-side key |
| Many users, each spends their own balance | Pollinations sign-in (OAuth) |

The same `sk_` key works for text, image, audio and video models on this host.

## Error handling

| Status | Meaning                                            |
| ------ | -------------------------------------------------- |
| 400    | Bad request — check `model`/`size`/`prompt` fields |
| 401    | Invalid/missing key, or a `pk_` App Key sent as a bearer token (it is not a credential) |
| 402    | Insufficient balance — top up, use keyless, or let the user authorize their own |
| 429    | Rate limit — back off and retry, or authenticate   |
| 5xx    | Upstream model failure — retry with another model  |

## Tips

- Iterate: keep the seed fixed while tuning the prompt, then vary the seed for
  alternatives.
- Long prompts work better than short ones; include style references
  ("flat vector illustration", "low-angle cinematic").
- For UI work, generate at the final aspect ratio, not square.
