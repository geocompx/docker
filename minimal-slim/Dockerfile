# Slim custom geospatial image built from rocker/r-ver, without RStudio or heavy CLI tools
FROM rocker/r-ver:4.6.2@sha256:110cf95959f349835d9885b80772332a2bae4512c19afce99828d4a194ebe84c

ENV GDAL_NUM_THREADS="ALL_CPUS" \
    GDAL_CACHEMAX="512" \
    VSI_CACHE="TRUE" \
    GDAL_HTTP_MULTIPLEX="YES"

# System dependencies: keep only what sf/terra/spData need at runtime/build time + multi-threaded OpenBLAS
# Remove unused third-party static .a archives in the same layer
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        libopenblas0-pthread \
        libgdal-dev \
        libgeos-dev \
        libproj-dev \
        libudunits2-dev \
        libssl-dev \
        curl \
    && find /usr/lib/*-linux-gnu -name "*.a" ! -name "*nonshared*" ! -name "libc.a" ! -name "libm.a" -delete \
    && rm -rf /usr/share/doc/* /usr/share/man/* /var/lib/apt/lists/*

# R packages: geocompx/geocompkg Imports + VS Code R extension (vscode-R v3+) dependencies
# Strip binary .so files and static vignettes in the same layer to reduce image size
ARG NCPUS=-1
COPY scripts/install-sess.sh /tmp/install-sess.sh

RUN install2.r --error --skipmissing --skipinstalled -n "${NCPUS}" \
        sf terra spData units dplyr methods languageserver httpgd jgd jdv rstudioapi processx ps later jsonlite svglite \
    && sh /tmp/install-sess.sh \
    && (find /usr/local/lib/R/site-library/*/libs -name '*.so' -exec strip --strip-unneeded {} + 2>/dev/null || true) \
    && rm -rf /usr/local/lib/R/site-library/*/doc /tmp/downloaded_packages /tmp/install-sess.sh

# Default command
CMD ["R"]
