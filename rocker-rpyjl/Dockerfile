FROM ghcr.io/geocompx/rocker-rpy

# Install latest stable Julia via official juliaup (avoids rocker install_julia.sh arch='unknown' 404)
RUN curl -fsSL https://install.julialang.org | sh -s -- -y --default-channel release --path /usr/local/julia \
    && ln -sf /usr/local/julia/bin/julia /usr/local/bin/julia \
    && ln -sf /usr/local/julia/bin/juliaup /usr/local/bin/juliaup \
    && julia --version

RUN R -e "install.packages('JuliaCall')"
RUN julia -e 'using Pkg; Pkg.add(["GeoInterface", "GeoFormatTypes", "Extents", "GeometryOps", "LibGEOS", "ArchGDAL", "GeoDataFrames", "Shapefile", "GeoJSON", "GeoParquet", "Rasters", "NCDatasets", "ZarrDatasets", "GRIBDatasets", "DataFrames", "CSV", "Plots", "Makie", "CairoMakie"])'
