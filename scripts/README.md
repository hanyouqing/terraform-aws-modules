# Scripts

| Script | Purpose |
|--------|---------|
| `quality-gate.sh` | `make fmt && make docs && make validate-modules` (git / Cursor hooks) |
| `terraform-workspace.sh` | Select/create Terraform workspace by environment |
| `aws-use.sh` | Export `AWS_PROFILE` / region and show caller identity |

## Git pre-commit

```bash
make install-hooks   # sets core.hooksPath=.githooks
```

On commit (when `.tf` / docs / Makefile are staged), `.githooks/pre-commit` runs `quality-gate.sh`.

Optional (pre-commit framework): `pre-commit install` — see `../.pre-commit-config.yaml`.

## Cursor hooks

Project hooks in `.cursor/hooks.json`:

- `afterFileEdit` (`.tf`): fmt the file + inject module README docs
- `stop`: full `quality-gate.sh` after an agent turn

See also `../terraform-wrapper.sh` for `-e <env> <terraform-args...>`.
