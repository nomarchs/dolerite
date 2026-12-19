# Coding agent declarations

One mise declaration per agent, named after the command `dolerite-default-agent` knows it by. Nothing loads these on their own: `dolerite-agent-enable <agent>` links one into `~/.config/mise/conf.d/`, so only the agents a user picked have a command.

Agent CLIs update themselves before they run, at most once every four hours (mise `auto_update`). Backend options go inside a tool's table, never in a `"tool[...]"` key: mise drops bracket options from a key whose value is a table, so a tool declared that way installs without them.

`../agent-accounts/` holds the wrappers that start Claude, Codex and Grok as the selected subscription account. They are separate because a user's own install of the CLI needs the wrapper but not mise's copy of the tool.
