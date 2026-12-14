# Claude

## Statusline

1. `brew install jq`

## Skills

Grouped in `skills/<group>/<name>`. Link each skill by name:

```bash
for s in ~/.dotfiles/claude/skills/*/*/; do ln -sfn "${s%/}" ~/.claude/skills/; done
```
