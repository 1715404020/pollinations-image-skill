# pollinations-image — image generation agent skill

An [Agent Skill](https://github.com/agentskills) that teaches AI agents to generate
images with [Pollinations](https://pollinations.ai) models through one REST call —
**no API key required**.

[![Made with pollinations.ai](https://raw.githubusercontent.com/pollinations/pollinations/main/packages/ui/src/brand/badge-made-with.svg)](https://pollinations.ai/?ref=badge)

![pollinations-image skill](images/screenshot.png)

## What it does

Agents often need to create visuals — icons, illustrations, thumbnails, concept
art, UI mockups — but most image APIs demand keys, accounts, and billing setup
before the first call. This skill documents the keyless path:

- `POST /v1/images/generations` — OpenAI-compatible, returns `b64_json` or `url`
- `POST /v1/images/edits` — edit an existing image with a prompt
- Model choice (`flux`, `gpt-image-*`, `seedream-*`), size, seed, negative prompt
- Error handling and iteration tips for agents

The skill file is plain Markdown with YAML frontmatter, so any Agent Skills
client can install it directly:

```
/.well-known/agent-skills/pollinations-image/SKILL.md
```

## Quick start

```bash
curl -s https://gen.pollinations.ai/v1/images/generations \
  -H "Content-Type: application/json" \
  -d '{"model": "flux", "prompt": "a red circle", "size": "1024x1024"}'
```

See [SKILL.md](SKILL.md) for the full reference.

## License

MIT
