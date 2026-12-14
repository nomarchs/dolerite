# Upstream

Dolerite started from a snapshot of Omarchy. The upstream history was not
imported.

| | |
|---|---|
| Repository | <https://github.com/omacom/omarchy> |
| Tag | `v4.5.0` (released 2026-11-05) |
| Commit | `ac2690cd7be4f47e4a255f5e2e78d904d436b068` |
| Commit date | 2026-11-05 02:48:30 UTC |

## Changes made during the import

- Removed `.github/workflows/`, because the workflows publish to upstream's
  infrastructure.
- Removed `.github/SECURITY.md` and `.github/ISSUE_TEMPLATE/config.yml`,
  because they direct reports and support requests to the Omarchy team.
- Replaced backgrounds, intro videos, theme previews and manual images
  whose license is not cleared with placeholders. See
  [CREDITS.md](CREDITS.md).
- Added the Dolerite copyright line to [LICENSE](LICENSE). The upstream
  copyright notice stays.

## Earlier name

Until 2026-12-14 the project was called Nomarchy: this repository was
`nomarchs/nomarchy`, its packages lived in the `[nomarchy]` repository on
`nomarchy.dev`. Releases up to `v0.1.0rc2` carry that name.
