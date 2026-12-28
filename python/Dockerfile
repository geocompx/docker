ARG PYTHON_BASE_IMAGE=python:3.15-slim-trixie@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a
FROM ${PYTHON_BASE_IMAGE}

LABEL devcontainer.metadata='[{"customizations":{"vscode":{"extensions":["quarto.quarto","ms-python.python","ms-toolsai.jupyter"],"settings":{"python.defaultInterpreterPath":"/usr/local/bin/python"}}}}]'

ENV QUARTO_PYTHON="/usr/local/bin/python" \
    RETICULATE_PYTHON="/usr/local/bin/python" \
    GDAL_NUM_THREADS="ALL_CPUS" \
    GDAL_CACHEMAX="512" \
    VSI_CACHE="TRUE" \
    GDAL_HTTP_MULTIPLEX="YES" \
    PYOGRIO_USE_ARROW="1"

# Configure dpkg to exclude documentation, manpages, and locale translations across all layers,
# and install dependencies, git, gh cli, and quarto in a single clean layer with SHA-256 inode deduplication
RUN printf "path-exclude /usr/share/doc/*\npath-exclude /usr/share/man/*\npath-exclude /usr/share/locale/*\npath-exclude /usr/share/info/*\n" > /etc/dpkg/dpkg.cfg.d/docker-no-doc \
    && apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        unzip \
        wget \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    && arch="$(dpkg --print-architecture)" \
    && QUARTO_VERSION="$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/quarto-dev/quarto-cli/releases/latest | sed 's#.*/tag/v##')" \
    && wget -q "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-${arch}.deb" \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh "./quarto-${QUARTO_VERSION}-linux-${arch}.deb" \
    && rm "quarto-${QUARTO_VERSION}-linux-${arch}.deb" \
    && python -c 'import os,hashlib; seen={}; [([os.unlink(p),os.link(seen[h],p)] if h in seen else seen.setdefault(h,p)) for r,_,fs in os.walk("/opt/quarto") for f in fs if not os.path.islink(p:=os.path.join(r,f)) and (s:=os.path.getsize(p))>4096 and (h:=(s,hashlib.sha256(open(p,"rb").read()).hexdigest()))]' \
    && rm -rf /usr/share/doc/* /usr/share/man/* /usr/share/locale/* /var/lib/apt/lists/*

# Install uv for fast Python package & project management
COPY --from=ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f /uv /uvx /usr/local/bin/

# Install requirements using uv, strip debug symbols from compiled C/C++ shared libraries,
# prune bundled package unit test suites/C++ headers, and hardlink duplicate files in site-packages
RUN apt-get update && apt-get install -y --no-install-recommends binutils \
    && wget -q -O /tmp/requirements.txt https://raw.githubusercontent.com/geocompx/geocompy/main/requirements.txt \
    && sed -i 's/==/>=/g' /tmp/requirements.txt \
    && uv pip install --system --no-cache -r /tmp/requirements.txt seaborn openpyxl statsmodels pyarrow polars geopolars \
    && PY_SITE="$(python -c 'import sysconfig; print(sysconfig.get_path("purelib"))')" \
    && (find "${PY_SITE}" -name "*.so*" -type f -exec strip --strip-unneeded {} + 2>/dev/null || true) \
    && (find "${PY_SITE}" -type d -name "tests" -prune -exec rm -rf {} + 2>/dev/null || true) \
    && rm -rf "${PY_SITE}/pyarrow/include" \
              "${PY_SITE}/numpy/_core/include" \
              "${PY_SITE}/numpy/f2py/src" \
              "${PY_SITE}/jupyterlab/galata" \
              "${PY_SITE}/jedi/third_party/django-stubs" \
    && (find "${PY_SITE}" -name "*.js.map" -delete 2>/dev/null || true) \
    && python -c 'import os,hashlib,sysconfig; site=sysconfig.get_path("purelib"); seen={}; [([os.unlink(p),os.link(seen[h],p)] if h in seen else seen.setdefault(h,p)) for r,_,fs in os.walk(site) for f in fs if not os.path.islink(p:=os.path.join(r,f)) and (s:=os.path.getsize(p))>4096 and (h:=(s,hashlib.sha256(open(p,"rb").read()).hexdigest()))]' \
    && apt-get purge -y --auto-remove binutils \
    && rm -rf /tmp/requirements.txt /var/lib/apt/lists/*
