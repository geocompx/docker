FROM rocker/geospatial:dev-osgeo@sha256:ec11e6e82cad929c0ee8638b924bcfdf78553416cd3ec2b8e50587658aafc5c6
RUN export MAKEFLAGS="-j$(nproc)" \
    && R -e "if (!requireNamespace('pak', quietly = TRUE)) install.packages('pak', repos = 'https://cloud.r-project.org/'); pak::pak('geocompx/geocompkg', upgrade = TRUE)" \
    && (strip --strip-unneeded /usr/local/lib/R/site-library/*/libs/*.so 2>/dev/null || true) \
    && rm -rf /usr/local/lib/R/site-library/*/doc /tmp/* /root/.cache/R/pkgcache /var/lib/apt/lists/*

# Set RStudio preferences (no inline code)
RUN printf '{\n    "rmd_chunk_output_inline": false\n}\n' > /etc/rstudio/rstudio-prefs.json
