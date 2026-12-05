# pollinations-image — image generation agent skill

An [Agent Skill](https://agentskills.io) that teaches AI agents to generate
images with [Pollinations](https://pollinations.ai) models through one REST call.

[![Made with pollinations.ai](https://raw.githubusercontent.com/pollinations/pollinations/main/packages/ui/src/brand/badge-made-with.svg)](https://pollinations.ai/?ref=badge)

![pollinations-image skill](images/screenshot.png)

## What it does

Agents often need to create visuals — icons, illustrations, thumbnails, concept
art, UI mockups — but most image APIs demand accounts and billing setup before
the first call. This skill documents the shortest path:

- `POST /v1/images/generations` — OpenAI-compatible, returns `b64_json` or `url`
- `POST /v1/images/edits` — edit an existing image with a prompt
- `GET /image/{prompt}` — keyless one-liner that returns image bytes directly
- Model choice (`flux`, `gpt-image-*`, `seedream-*`), size, seed, negative prompt
- Error handling and iteration tips for agents

Generation can run without an account. For anything past prototyping the skill
documents two authenticated paths: an **app-owned server-side key** (one
deployment pays, the secret stays on the server) and **Pollinations sign-in** —
the OAuth 2.1 authorization-code + PKCE flow (or the device flow for CLIs) that
issues a short-lived, budget-capped `sk_` key so each user spends their own
Pollen. A key also raises rate limits and unlocks paid models.

The skill file is plain Markdown with YAML frontmatter, so any Agent Skills
client can install it directly.

## Quick start

```bash
curl -s https://gen.pollinations.ai/v1/images/generations \
  -H "Content-Type: application/json" \
  -d '{"model": "flux", "prompt": "a red circle", "size": "1024x1024"}'
```

That call is keyless. To authenticate, either send a server-side key:

```bash
-H "Authorization: Bearer $POLLINATIONS_API_KEY"
```

or, for multi-user apps, run the Pollinations sign-in flow described in
[SKILL.md](SKILL.md#authentication) and send the user-authorized `sk_` key the
same way.

See [SKILL.md](SKILL.md) for the full reference.

## License

MIT
