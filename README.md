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

Generation can run without an account. Some deployments of
`gen.pollinations.ai` answer keyless calls from shared or datacenter IPs with
`401`, so the skill tells the agent to send an API key from
[enter.pollinations.ai/keys](https://enter.pollinations.ai/keys) when the
keyless attempt fails. A key also raises rate limits and unlocks paid models.

The skill file is plain Markdown with YAML frontmatter, so any Agent Skills
client can install it directly.

## Quick start

```bash
curl -s https://gen.pollinations.ai/v1/images/generations \
  -H "Content-Type: application/json" \
  -d '{"model": "flux", "prompt": "a red circle", "size": "1024x1024"}'
```

Add `-H "Authorization: Bearer $POLLINATIONS_API_KEY"` if the keyless call
returns `401`.

See [SKILL.md](SKILL.md) for the full reference.

## License

MIT
