# AGENTS.md

This repository is the `kubosho-skills` Claude Code plugin marketplace. Each skill set ships as a plugin under `plugins/`. `kshelf` collects skills for everyday development. Claude Code namespaces each skill by its plugin name, so a kshelf skill is invoked as `kshelf:<skill-name>`.

## Structure

- `apm.yml` - Marketplace source; `apm pack` generates both marketplace files from it
- `.claude-plugin/marketplace.json` - Generated Claude Code marketplace catalog
- `.agents/plugins/marketplace.json` - Generated Codex marketplace catalog
- `plugins/kshelf/` - The kshelf plugin
  - `.claude-plugin/plugin.json` - Plugin manifest (`name`, `description`, `version`, `author`)
  - `apm.yml` - APM package manifest; `includes` lists every shipped file
  - `skills/<skill-name>/SKILL.md` - Skill definition with frontmatter (`name`, `description`)
  - `agents/<agent-name>.md` - Subagent definition

## Adding a New Skill

1. Create `plugins/kshelf/skills/<skill-name>/SKILL.md` with frontmatter (`name`, `description`) and skill instructions
2. Add every file of the skill to `includes` in `plugins/kshelf/apm.yml`
3. Bump `version` in `plugins/kshelf/.claude-plugin/plugin.json`, `plugins/kshelf/apm.yml`, and the `kshelf` package in `apm.yml`
4. Run `apm pack` to regenerate both marketplace files
