# Flipper Zero App Template

This repository is a clean starter for Flipper Zero external apps.

You can use it in two ways:

- copy this folder and rename the app metadata for a manual starting point
- generate a fresh project with the included script

## Generate a new project

From this repo root:

```bash
./scripts/new_flipper_app.sh ../flipper_signal_lab signal_lab "Signal Lab"
```

That command will:

- create a new directory at `../flipper_signal_lab`
- generate `application.fam`, `signal_lab.c`, `README.md`, and `.gitignore`
- create a local `.venv/`
- install `ufbt`
- run `ufbt update`

If you only want the files and do not want Python bootstrap yet:

```bash
./scripts/new_flipper_app.sh --no-bootstrap ../flipper_signal_lab signal_lab "Signal Lab"
```

If you want the local environment but want to skip the initial SDK sync:

```bash
./scripts/new_flipper_app.sh --skip-update ../flipper_signal_lab signal_lab "Signal Lab"
```

## Root template contents

The root app is now a minimal placeholder app with no BLE-specific code.

- `application.fam` contains neutral metadata you can rename
- `flipper_template.c` is a small fullscreen starter app
- `template/` contains the files used by the project generator
- `scripts/new_flipper_app.sh` creates a new app folder from those templates

## Manual copy workflow

If you want to duplicate this folder directly instead of using the generator, update these first:

1. Rename `flipper_template.c` to your real app id, for example `signal_lab.c`.
2. Change `appid`, `name`, and `entry_point` in `application.fam`.
3. Rename the C entry point function to match the new `entry_point` value.

## Build

If you bootstrap a copied or generated project with uFBT, the standard commands are:

```bash
./.venv/bin/ufbt update
./.venv/bin/ufbt
./.venv/bin/ufbt launch
```