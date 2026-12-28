# AGENTS.md

This repository is the `kubosho-skills` Claude Code plugin marketplace. Each skill set ships as a plugin under `plugins/`. `kshelf` collects skills for everyday development. Claude Code namespaces each skill by its plugin name, so a kshelf skill is invoked as `kshelf:<skill-name>`.

## Structure

- `.bumpversion.toml` - Lists the files that hold the kshelf version
- `apm.yml` - Marketplace source; `apm pack` generates both marketplace files from it
- `.claude-plugin/marketplace.json` - Generated Claude Code marketplace catalog
- `.agents/plugins/marketplace.json` - Generated Codex marketplace catalog
- `plugins/kshelf/` - The kshelf plugin
  - `.claude-plugin/plugin.json` - Plugin manifest (`name`, `description`, `version`, `author`)
  - `apm.yml` - APM package manifest; `includes` lists every shipped file
  - `skills/<skill-name>/SKILL.md` - Skill definition with frontmatter (`name`, `description`)
  - `agents/<agent-name>.agent.md` - Subagent definition

## Adding a new skill

1. Create `plugins/kshelf/skills/<skill-name>/SKILL.md` with frontmatter (`name`, `description`) and skill instructions
2. Add every file of the skill to `includes` in `plugins/kshelf/apm.yml`
3. Bump the version as described in "Releasing kshelf"

## Releasing kshelf

Choose the pull request title by whether the change affects how an agent behaves:

- `feat:` or `fix:` when it does, including wording fixes that prevent a misreading. Raise the kshelf version
- `docs:` when it does not, such as heading case or a change outside `plugins/kshelf/`. Do not raise the version. The change ships with the next release

CI fails when a pull request changes `plugins/kshelf/` without raising the version, unless its title starts with `docs:`.

To release:

1. Run `bump-my-version bump <major|minor|patch>` (install it with `brew install bump-my-version`). It updates every file that holds the version and runs `apm pack` to regenerate both marketplace files
2. Merge the pull request. CI tags the new version and publishes a GitHub Release with generated notes

Release notes group pull requests by label, and CI sets the label from the pull request title:

| Title | Label | Section |
|-------|-------|---------|
| `<type>!:` | `breaking-change` | Breaking Changes |
| `feat:` | `enhancement` | Features |
| `fix:` | `bug` | Bug Fixes |
| `docs:` | `documentation` | Documentation |
| `ci:` | `ci` | Excluded |
| Others | None | Other Changes |

Add the `ignore-for-release` label by hand to exclude any other pull request.
