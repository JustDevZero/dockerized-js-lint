# Self-contained JS linting/formatting toolbox.
#
# Builds an image with eslint + prettier + a baked-in flat config, so the
# host needs no node/npm and projects need no package.json / node_modules.
#
# Build:  ~/Projects/docker-js-tools/build.sh
# Use:    jslint <files...>   /   jsfmt <files...>   (wrappers in ~/.local/bin)
FROM node:22-slim

WORKDIR /opt/jstools

# Tools + everything the baked config imports live INSIDE the image, never
# in the linted project. Add plugins here if the config grows to need them.
RUN npm init -y >/dev/null 2>&1 \
    && npm install --no-fund --no-audit \
        eslint@9 \
        @eslint/js@9 \
        globals \
        prettier@3

# Baked-in flat config. Loaded explicitly by the jslint wrapper via --config,
# so it applies uniformly regardless of the project being linted.
COPY eslint.config.mjs /opt/jstools/eslint.config.mjs

# Let the config resolve its imports (globals, @eslint/js) and expose the
# tool binaries on PATH.
ENV NODE_PATH=/opt/jstools/node_modules
ENV PATH=/opt/jstools/node_modules/.bin:$PATH

# Reset node image's default entrypoint so the wrappers call eslint/prettier
# directly.
ENTRYPOINT []
CMD ["bash"]
