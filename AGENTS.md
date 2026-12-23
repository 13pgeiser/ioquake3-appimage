# AGENTS.md

Builds an ioquake3 AppImage (client `ioquake3` + dedicated server `ioq3ded`) via Docker. No test suite — verification is a successful `build.sh` run.

## Commands

```bash
./build.sh            # full build; requires Docker and the bash-scripts submodule
./build.sh <cmd>      # instead of building, run <cmd> inside the Docker image
./clean.sh            # removes generated ioq3/, docker/, release/ only (git-tracked files untouched)
```

- First step of `build.sh` is a shfmt + shellcheck lint gate over `./*.sh`; a lint failure aborts the build. Format shell scripts accordingly.
- `build.sh` only clones `ioq3/` if the directory does not exist — to pick up upstream changes, update/delete `ioq3/` yourself first.
- Local `ioq3/` is rsynced into the Docker context (excluding `build/`) before the image build; keep the local checkout clean of generated files.

## Dockerfile gotcha

The tracked top-level `Dockerfile` is **stale/generated (debian:buster, "DO NOT EDIT")** and is not used by the current pipeline. The real build context is regenerated at `docker/Dockerfile` on every `build.sh` run (base: debian:trixie-slim, via helpers in the `bash-scripts` submodule). Never hand-edit files under `docker/` — they are recreated and edits are lost. Change build steps in `build.sh` instead.

## Submodule

`bash-scripts` (https://github.com/13pgeiser/bash-scripts.git) provides the docker/shfmt helpers (`docker_setup`, `dockerfile_create`, `dockerfile_appimage`, `DOCKER_RUN_I`, …) sourced by `build.sh`. If the directory is missing, `build.sh` inits submodules itself.

## Release / CI

- Pushing a git tag triggers `.github/workflows/publish.yml`, which checks out with submodules, runs `bash ./build.sh`, and publishes `release/*` (ioquake3.tgz, pk3s zip, id demo installer) as a GitHub release.
- `release/ioquake3.tgz` layout matters: the AppImage locates game data (`baseq3/`, `missionpack/`) next to itself; `AppRun` resolves the data dir from `$APPIMAGE` → `$OWD` → `$APPDIR`. If you change data paths, update `AppRun` and the tarball layout together.

## Maintenance workflow (MAINTENANCE.md)

1. Fetch upstream ioq3 changes; check whether `build.sh` needs adaptation.
2. Run `./build.sh` and verify.
3. Push upstream ioq3 commits to the mirror https://github.com/13pgeiser/ioq3.git.