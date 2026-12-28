

<!-- README.md is generated from README.qmd. Please edit that file -->

# Geocomputation with Docker

[![CI/CD](https://github.com/geocompx/docker/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/geocompx/docker/actions/workflows/ci.yml?query=branch%3Amain)
[![GHCR
Downloads](https://img.shields.io/badge/GHCR_downloads-46.1k-blue?style=plastic&logo=github)](https://github.com/orgs/geocompx/packages?repo_name=docker)

This repo provides Docker images for geographic research and reproducing
code from the books *Geocomputation with R* and *Geocomputation with
Python*, building on the [Rocker
Project](https://www.rocker-project.org/).

``` bash
# Latest rocker/geospatial + geocompr dependencies
docker run -e PASSWORD=pw --rm -p 8786:8787 ghcr.io/geocompx/latest
# With up-to-date OSGeo packages and qgisprocess:
docker run -e PASSWORD=pw --rm -p 8786:8787 ghcr.io/geocompx/osgeo
```

Log in at http://localhost:8786/ with username `rstudio` and the
password from the command (e.g. `pw`).

``` bash
# Shell-only, no RStudio:
docker run -e PASSWORD=pw --rm -ti ghcr.io/geocompx/latest /bin/bash
# Bind-mount your working directory:
docker run -d -p 8786:8787 -v $(pwd):/home/rstudio/data -e PASSWORD=pw ghcr.io/geocompx/minimal
# Pin a specific version (date tag):
docker run -d -p 8786:8787 -v $(pwd):/home/rstudio/data -e PASSWORD=pw ghcr.io/geocompx/minimal:date_2024-10-14
```

## Devcontainers and VS Code support

The R-enabled images (`latest`, `minimal`, `osgeo`, `pythonr`) support
VS Code Devcontainers. Open the repo in VS Code and it will detect the
`.devcontainer/devcontainer.json` configuration automatically.

## Versions

The base image is `rocker/geospatial` from
[rocker-versioned2](https://github.com/rocker-org/rocker-versioned2). We
provide variants with different package sets and library versions:

| Image | Command | Size (compressed, GiB) | Downloads | Description |
|:---|:---|:---|:---|:---|
| [python](https://github.com/geocompx/docker/pkgs/container/python) | [docker pull ghcr.io/geocompx/python](https://github.com/geocompx/docker/blob/main/python/Dockerfile) | 0.53 GiB | 4.32K | Python + geospatial libraries |
| [minimal-slim](https://github.com/geocompx/docker/pkgs/container/minimal-slim) | [docker pull ghcr.io/geocompx/minimal-slim](https://github.com/geocompx/docker/blob/main/minimal-slim/Dockerfile) | 0.54 GiB | 292 | Slim R + geospatial without RStudio |
| [pythonr](https://github.com/geocompx/docker/pkgs/container/pythonr) | [docker pull ghcr.io/geocompx/pythonr](https://github.com/geocompx/docker/blob/main/pythonr/Dockerfile) | 1.22 GiB | 2.15K | Python + R + geospatial libraries |
| [minimal](https://github.com/geocompx/docker/pkgs/container/minimal) | [docker pull ghcr.io/geocompx/minimal](https://github.com/geocompx/docker/blob/main/minimal/Dockerfile) | 1.65 GiB | 6.68K | Lightweight R + core geospatial libs |
| [latest](https://github.com/geocompx/docker/pkgs/container/latest) | [docker pull ghcr.io/geocompx/latest](https://github.com/geocompx/docker/blob/main/Dockerfile) | 1.71 GiB | 4.4K | Default full geocompx environment |
| [rocker-rpy](https://github.com/geocompx/docker/pkgs/container/rocker-rpy) | [docker pull ghcr.io/geocompx/rocker-rpy](https://github.com/geocompx/docker/blob/main/rocker-rpy/Dockerfile) | 1.93 GiB | 4.64K | R + Python scientific stack |
| [osgeo](https://github.com/geocompx/docker/pkgs/container/osgeo) | [docker pull ghcr.io/geocompx/osgeo](https://github.com/geocompx/docker/blob/main/osgeo/Dockerfile) | 2.25 GiB | 3.81K | R with latest OSGeo GDAL/PROJ/GEOS |
| [suggests](https://github.com/geocompx/docker/pkgs/container/suggests) | [docker pull ghcr.io/geocompx/suggests](https://github.com/geocompx/docker/blob/main/suggests/Dockerfile) | 2.39 GiB | 5.95K | Full R dependencies for geocompx |
| [rust](https://github.com/geocompx/docker/pkgs/container/rust) | [docker pull ghcr.io/geocompx/rust](https://github.com/geocompx/docker/blob/main/rust/Dockerfile) | 2.65 GiB | 4.21K | R + Rust toolchain |
| [buildbook](https://github.com/geocompx/docker/pkgs/container/buildbook) | [docker pull ghcr.io/geocompx/buildbook](https://github.com/geocompx/docker/blob/main/buildbook/Dockerfile) | 2.77 GiB | 2.61K | Pre-configured book build environment |
| [rocker-rpyjl](https://github.com/geocompx/docker/pkgs/container/rocker-rpyjl) | [docker pull ghcr.io/geocompx/rocker-rpyjl](https://github.com/geocompx/docker/blob/main/rocker-rpyjl/Dockerfile) | 2.90 GiB | 2.88K | R + Python + Julia multi-language |
| [qgis](https://github.com/geocompx/docker/pkgs/container/qgis) | [docker pull ghcr.io/geocompx/qgis](https://github.com/geocompx/docker/blob/main/qgis/Dockerfile) | 3.37 GiB | 4.22K | QGIS desktop GIS environment |

Add `:tagname` after `ghcr.io/geocompx/<image>` for a specific version
(see
[packages](https://github.com/geocompx/docker/pkgs/container/minimal)).

### Building leaner custom images

For users who want smaller images or different packages, a reference
[`minimal-slim/Dockerfile`](minimal-slim/Dockerfile) shows how to build
from `rocker/r-ver` without RStudio or heavy CLI tools, using
[`rocker-versioned2`
scripts](https://github.com/rocker-org/rocker-versioned2/tree/master/scripts):

``` dockerfile
FROM rocker/r-ver:4.6.2
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgdal-dev libgeos-dev libproj-dev \
    && rm -rf /var/lib/apt/lists/*
RUN install2.r sf terra spData
```

Available rocker-versioned2 scripts:

- [`install_geospatial.sh`](https://github.com/rocker-org/rocker-versioned2/blob/master/scripts/install_geospatial.sh) -
  GDAL, PROJ, GEOS + sf, terra, raster, stars, sp
- [`install_rstudio.sh`](https://github.com/rocker-org/rocker-versioned2/blob/master/scripts/install_rstudio.sh) -
  RStudio Server with S6 supervisor
- [`install_python.sh`](https://github.com/rocker-org/rocker-versioned2/blob/master/scripts/install_python.sh) -
  Python 3 + reticulate
- [`install_tidyverse.sh`](https://github.com/rocker-org/rocker-versioned2/blob/master/scripts/install_tidyverse.sh) -
  Tidyverse stack
- [`install_quarto.sh`](https://github.com/rocker-org/rocker-versioned2/blob/master/scripts/install_quarto.sh) -
  Quarto CLI

## Examples

### Python

The `python` image provides Python geospatial packages (pandas,
geopandas, movingpandas, osmnx, matplotlib, shapely, seaborn). The
`pythonr` image adds R on top.

``` bash
docker pull ghcr.io/geocompx/python
docker run -e PASSWORD=pw --rm -ti ghcr.io/geocompx/python /bin/bash
python3 -c "import geopandas; print(geopandas.__version__)"
```

For R + Python interop, run `ghcr.io/geocompx/pythonr` and use
`reticulate` from R.

### QGIS

The `qgis` image includes QGIS, GRASS, and SAGA.

``` bash
docker run --rm -ti ghcr.io/geocompx/qgis /bin/bash
qgis --version
```

QGIS algorithms are accessible from R via `qgisprocess`:

``` r
pak::pak("paleolimbot/qgisprocess")
qgis_algs = qgisprocess::qgis_algorithms()
nrow(qgis_algs)
table(qgis_algs$provider)
```

With GRASS and SAGA available as providers, you have access to ~970
algorithms.

### osgeo

For testing against recent GDAL/PROJ/GEOS versions:

``` bash
docker run -d -p 8786:8787 -v $(pwd):/home/rstudio/data \
  -e USERID=$UID -e PASSWORD=pw ghcr.io/geocompx/osgeo
```

## Building the images locally

``` bash
docker build -f qgis/Dockerfile -t geocompx/qgis .
docker build -f minimal/Dockerfile -t geocompx/minimal .
```

### Using GitHub PAT with BuildKit secret mounts

Some images (`suggests`, `rust`) install packages from GitHub
repositories. Pass a GitHub PAT securely with BuildKit:

``` bash
echo "your_github_token" > GITHUB_PAT.txt
DOCKER_BUILDKIT=1 docker build --secret id=GITHUB_PAT,src=GITHUB_PAT.txt -t geocompx/suggests suggests
```
