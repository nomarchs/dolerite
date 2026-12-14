# Command Metadata

Read this before adding or changing commands in `bin/`.

Commands in `bin/` can declare CLI metadata in comments near the top of the
file. `bin/dolerite` scans the first 80 lines, and tests expect command metadata
to remain valid.

Supported metadata keys:

- `# dolerite:group=...` - override the command group inferred from the filename
- `# dolerite:name=...` - override the command name inferred from the filename
- `# dolerite:summary=...` - short help text
- `# dolerite:args=...` - usage arguments
- `# dolerite:examples=...` - examples separated with ` | `
- `# dolerite:alias=...` / `# dolerite:aliases=...` - alternate routes
- `# dolerite:hidden=true` - hide from default command listings
- `# dolerite:requires-sudo=true` - mark commands that require sudo

Only use `dolerite:examples` where there are args that need explaining.

Prefer explicit metadata for user-facing commands. Keep routes consistent with
the filename unless there is a deliberate alias or compatibility route.

Example:

```bash
# dolerite:summary=Take a screenshot
# dolerite:args=[smart|region|windows|fullscreen] [slurp|copy]
# dolerite:examples=dolerite screenshot | dolerite capture screenshot region
```
