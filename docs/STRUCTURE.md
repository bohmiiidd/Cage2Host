# Project Structure

This repository is now organized around **runtime role**, not random placement.

## Top-level layout

- `start.sh` → single public entrypoint (mode dispatcher)
- `core/` → routing/build/runtime internals
- `config/` → declarative configuration and generated route table
- `bin/` → direct exploit scripts (XPL routes)
- `modules/` → reusable modules (MOD/AUTO routes)
  - `modules/auto-mode/` → scripts used in `--auto` chained mode
  - `modules/mounts/` → mount/proc-sys checks
  - `modules/unix-socket/` → docker/unix socket helpers
- `utility/` → utility mode payload orchestrator
- `themes/` → UI/logging theme helpers
- `docs/` → project documentation

## Naming conventions

- Use **kebab-case** for script names (`check-proc-sys-escape.sh`).
- Keep legacy names only as compatibility wrappers.
- Avoid mixed-case and typo-based file names in new code.

## Compatibility aliases

The following legacy script names are kept as wrappers only:

- `modules/auto-mode/check_proc_sys_scape.sh` → `check-proc-sys-escape.sh`
- `modules/auto-mode/nameSPACE-mapping.sh` → `namespace-mapping.sh`

`core/utils.sh` skips these wrappers when generating AUTO routes to avoid duplicates.
