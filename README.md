# docker-js-tools

Dockerized **eslint** + **prettier** for linting/formatting browser JS without
installing node/npm on the host and without adding `package.json` /
`node_modules` to each project.

## Contents

| File | Purpose |
|------|---------|
| `Dockerfile` | Builds `js-tools:latest` — node + eslint 9 + prettier 3 + baked-in config |
| `eslint.config.mjs` | Flat config baked into the image (browser env, jQuery + `grecaptcha` globals) |
| `build.sh` | Builds/rebuilds the image |

Wrappers live in `~/.local/bin`:

| Command | Wraps | Example |
|---------|-------|---------|
| `jslint` | eslint | `jslint src/app.js` · `jslint --fix .` · `jslint` (lints `.`) |
| `jsfmt`  | prettier | `jsfmt --check .` · `jsfmt --write file.js` |

## Setup

```bash
make install      # builds the image and installs jslint/jsfmt into ~/.local/bin
make check        # smoke-test (prints eslint/prettier versions)
```

Other targets: `make build`, `make uninstall`, `make clean`, `make help`.
Override the install dir with `make install PREFIX=/somewhere/bin`.

## Notes

- The wrappers mount `$PWD` at `/work` and run as `$(id -u):$(id -g)`, so
  `--fix` / `--write` edits stay owned by you.
- `jslint` always uses the **baked-in** config (`--config`), ignoring any
  project-local eslint config — by design, for a uniform global linter.
- To change rules/globals or add eslint plugins: edit `eslint.config.mjs`
  (and add the plugin to the `npm install` in `Dockerfile`), then rerun
  `build.sh`.
- Tools and plugins live **inside the image**, never in the linted project.

## License

[0BSD](LICENSE) (Zero-Clause BSD) — do whatever, no attribution required.
Note that eslint and prettier themselves are pulled from npm at build time
and remain under their own (MIT) licenses; this repo only covers the glue
(wrappers, Makefile, Dockerfile, config).
