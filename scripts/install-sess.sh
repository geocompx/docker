#!/bin/sh
# Install the sess R package bundled in the latest vscode-R extension
# (.vsix), without calling api.github.com (unauthenticated requests are
# rate-limited to 60/hour per IP, which fails shared CI runners).
#
# The latest release tag is resolved from the releases/latest redirect,
# and the asset is downloaded directly from releases/download/<tag>/.
# Uses curl when available, otherwise wget. POSIX sh only (dash-safe).
set -eu

VSIX_URL_BASE="https://github.com/REditorSupport/vscode-R/releases"

if command -v curl >/dev/null 2>&1; then
    VSIX_TAG="$(curl -fsSL -o /dev/null -w '%{url_effective}' "${VSIX_URL_BASE}/latest" | sed 's#.*/tag/##')"
    VSIX_VERSION="$(printf '%s' "${VSIX_TAG}" | sed 's/^v//')"
    curl -fsSL -o /tmp/vscode-r.vsix "${VSIX_URL_BASE}/download/${VSIX_TAG}/r-${VSIX_VERSION}.vsix"
else
    VSIX_TAG="$(wget -qO- "${VSIX_URL_BASE}/latest" | grep -o 'releases/tag/v[0-9][^" ]*' | head -1 | sed 's#.*/##')"
    VSIX_VERSION="$(printf '%s' "${VSIX_TAG}" | sed 's/^v//')"
    wget -q -O /tmp/vscode-r.vsix "${VSIX_URL_BASE}/download/${VSIX_TAG}/r-${VSIX_VERSION}.vsix"
fi

Rscript -e "tf <- '/tmp/vscode-r.vsix'; td <- tempfile(); f <- unzip(tf, list = TRUE)[['Name']]; unzip(tf, files = f[startsWith(f, 'extension/dist/resources/sess/')], exdir = td); install.packages(file.path(td, 'extension/dist/resources/sess'), repos = NULL, type = 'source', quiet = TRUE); unlink(c(tf, td), recursive = TRUE)"
