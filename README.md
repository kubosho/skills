# kubosho-skills

A [Claude Code plugin marketplace](https://code.claude.com/docs/en/plugin-marketplaces) that collects kubosho's skill sets. Each skill set ships as a plugin under `plugins/`.

## kshelf

`kshelf` collects skills for everyday development. Claude Code namespaces skills by plugin name, so each skill is invoked as `kshelf:<skill-name>`, for example `/kshelf:anti-slop-code`.

| Skills | Description |
|--------|-------------|
| `anti-slop-code` | Write intentional, minimal code that avoids generic AI-generated patterns |
| `anti-slop-comment` | Avoid code comments through structure, tests, and lint rules, and write only what those cannot carry |
| `baseline` | Check Baseline status of web features via Web Platform Status API |
| `devnavi-init`, `devnavi-stuck`, `devnavi-review`, `devnavi-wrapup` | Pair-programming learning support for code you write yourself: start, get unstuck, review, and wrap up |
| `rebuild-commits` | Rebuild a branch's commits from the net diff so no commit adds code that a later commit rewrites or removes |
| `spec-driven-development`, `spec-authoring`, `spec-implement`, `spec-implementation-check` | Run spec-driven development: author a spec, implement one task identified by AC-N, and check the diff against it |
| `test-principles` | Principles for writing high-quality automated tests, based on Kent Beck, Kent C. Dodds, and t-wada |

`kshelf` also bundles a `negative-requirements-reviewer` subagent that `spec-implementation-check` calls.

## Install with Claude Code

```shell
/plugin marketplace add kubosho/skills
/plugin install kshelf@kubosho-skills
```

## Install with APM

Register the marketplace and install for the shared agent-skills target:

```shell
apm marketplace add kubosho/skills --name kubosho-skills
apm install kshelf@kubosho-skills --target agent-skills
```

The `agent-skills` target deploys skills only. Install with `--target claude`
or `--target codex` to get `negative-requirements-reviewer` as well.

## Install for Codex CLI

Use the same marketplace with Codex as the installation target:

```shell
apm marketplace add kubosho/skills --name kubosho-skills
apm install kshelf@kubosho-skills --target codex
```

## Manual Claude skill links

Alternatively, clone the repository and symlink individual skills. Skills linked this way are not namespaced, so they are invoked without the `kshelf:` prefix.

```shell
git clone https://github.com/kubosho/skills.git

# Symlink each skill you want to use
ln -s /path/to/skills/plugins/kshelf/skills/anti-slop-code ~/.claude/skills/anti-slop-code

# spec-implementation-check calls this subagent
ln -s /path/to/skills/plugins/kshelf/agents/negative-requirements-reviewer.agent.md ~/.claude/agents/negative-requirements-reviewer.md
```

kshelf 1.3.0 renamed the subagent file from `negative-requirements-reviewer.md` to `negative-requirements-reviewer.agent.md`. If you linked the old file name, `git pull` leaves your link pointing to a file that no longer exists. Run this command to point the link to the new file:

```shell
ln -sf /path/to/skills/plugins/kshelf/agents/negative-requirements-reviewer.agent.md ~/.claude/agents/negative-requirements-reviewer.md
```

## License

[MIT](LICENSE)
