# mise-managed tools

Read this before adding or changing a mise-managed tool. Default tools belong in `etc/mise/conf.d/dolerite-tools.toml`, which the settings package installs; `install/user/mise.sh` creates their native mise shims during user setup. Coding agents are not default tools: each has a declaration in `default/mise/agents/`, which `dolerite-agent-enable` links into `~/.config/mise/conf.d/` for a user who picks that agent.

## Leave the user's config alone

Dolerite does not write `~/.config/mise/config.toml`; it is the user's, for overriding what Dolerite ships. Settings go in `etc/mise/conf.d/dolerite.toml`, which still loads after a user opts out of the default tools, and tools in `dolerite-tools.toml`. A command that installs a default tool runs `mise install <tool>` when `dolerite-mise-default-tools declares <tool>`, and `mise use -g` only for a user who opted out. `mise use -g` on a declared tool would copy the declaration's options, `lazy = true` included, into the user's config.

## Declare a default tool

Use a registry shorthand and set `lazy = true` so the first command invocation installs the tool. Follow the existing defaults' release policy: `minimum_release_age = "0s"` makes new releases eligible immediately.

```toml
[tools]
gh = { version = "latest", lazy = true, minimum_release_age = "0s" }
```

Lazy defaults need mise 2026.10.11 or newer. Older releases install every lazy tool nobody has run yet. Before 2026.10.11, a bare `mise upgrade`, which `dolerite update` and `mup` run, does it. In 2026.10.7 and 2026.10.8, the `auto_update` check a shell prompt starts did it too.

Agent declarations use the same form in their own file, and also set `auto_update = "4h"`, so mise upgrades them before they run (at most once every four hours) instead of leaving them on whatever version was installed first. Leave it off for tools that mise itself calls, such as `gh`, which is mise's GitHub credential helper.

```toml
[tools]
codex = { version = "latest", lazy = true, auto_update = "4h", minimum_release_age = "0s" }
```

Do not add handwritten wrappers for ordinary tools. Hermes keeps its custom installer because it needs Python 3.13 and must defer to Hermes Desktop when that app owns the command.

## Choose the registry name

Before adding a GitHub- or Aqua-backed tool, run `mise registry <name>` and inspect the result. The tool name and command may differ: `oh-my-pi` provides `omp`, for example.

Use the registry shorthand instead of an explicit `github:` or `aqua:` backend. Shorthands let mise use <https://mise-versions.jdx.dev> for cached version and public GitHub release metadata, reducing GitHub API requests during installation and updates.

If a GitHub- or Aqua-backed tool has no registry entry, request one upstream with the repository or package URL and the required command name. Wait for that entry before adding the tool to Dolerite; do not substitute an explicit `github:` or `aqua:` declaration.

## Handle backend exceptions

Other explicit backends, such as `pipx:`, may be used when their behavior or options are required. Check that a shorthand refers to the intended tool: `cf` names Cloud Foundry in mise's registry, so the Cloudflare CLI would need `npm:cf`.

When an explicit backend has no registry binary metadata, declare the commands mise should create lazy shims for:

```toml
[tools]
"npm:freebuff" = { version = "latest", lazy = true, auto_update = "4h", lazy_bins = ["freebuff"], minimum_release_age = "0s" }
```

After changing declarations, verify that `mise reshim --system` creates the expected commands in an isolated test environment. Test first-use installation as well as an already-installed tool; a declaration alone does not prove its shim works.
