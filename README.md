# opm_combined

A combined build repository for the [Open Porous Media (OPM)](https://opm-project.org/) simulation stack. It uses **git subtrees** to host the following OPM modules in a single repository, allowing them to be built together with one CMake invocation:

| Subtree prefix | Upstream repository |
|---|---|
| `opm-common/` | https://github.com/OPM/opm-common |
| `opm-grid/` | https://github.com/OPM/opm-grid |
| `opm-simulators/` | https://github.com/OPM/opm-simulators |

---

## Prerequisites

Install the required system packages before building. On Ubuntu/Debian:

```bash
sudo apt-get update
sudo apt-get install -y \
    build-essential cmake ninja-build \
    libboost-all-dev \
    libblas-dev liblapack-dev \
    libsuitesparse-dev \
    libdune-common-dev libdune-geometry-dev \
    libdune-grid-dev libdune-localfunctions-dev \
    libdune-istl-dev \
    libopenmpi-dev \
    python3-dev python3-pip \
    libtinyxml2-dev libfmt-dev \
    libopm-common-dev libopm-grid-dev   # optional if building from source
```

> **Note:** The exact DUNE and OPM dependency versions must match what the upstream modules require. Refer to the [OPM dependency page](https://opm-project.org/?page_id=239) for a complete and up-to-date list.

---

## Cloning this repository

```bash
git clone https://github.com/hnil/opm_combined.git
cd opm_combined
```

All three OPM modules are already embedded as subtrees inside the repository, so **no additional `git submodule init` or `git clone` steps are needed**. The source code for `opm-common`, `opm-grid`, and `opm-simulators` is present directly under the corresponding directories.

---

## Building

### Out-of-source build (recommended)

```bash
# From the root of the repository
mkdir build && cd build

# Configure – adjust CMAKE_BUILD_TYPE to Debug / Release / RelWithDebInfo
cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -G Ninja            # optional; remove to use Make instead

# Build all modules
ninja            # or: make -j$(nproc)
```

### Running the tests

```bash
cd build
ctest --output-on-failure
```

### Useful CMake options

| Option | Default | Description |
|---|---|---|
| `CMAKE_BUILD_TYPE` | (none) | `Release`, `Debug`, or `RelWithDebInfo` |
| `CMAKE_INSTALL_PREFIX` | `/usr/local` | Installation prefix |
| `OPM_ENABLE_PYTHON` | `ON` | Build Python bindings in opm-common |
| `BUILD_TESTING` | `ON` | Build and register CTest tests |

Example with extra options:

```bash
cmake .. \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=$HOME/.local \
    -DOPM_ENABLE_PYTHON=OFF \
    -G Ninja
```

---

## Working with the git subtrees

Each subdirectory (`opm-common`, `opm-grid`, `opm-simulators`) is managed as a **git subtree** – not a submodule. The full history of each upstream module is squashed into the main repository history.

### One-time setup: add the upstream remotes

You only need to do this once per local clone:

```bash
git remote add opm-common    https://github.com/OPM/opm-common.git
git remote add opm-grid      https://github.com/OPM/opm-grid.git
git remote add opm-simulators https://github.com/OPM/opm-simulators.git
```

Verify the remotes are set up correctly:

```bash
git remote -v
```

### Pulling upstream changes into this repository

The `update.sh` script automates the subtree pull workflow. It merges the latest `master` branch from each upstream into the corresponding subtree prefix:

```bash
bash update.sh
```

To pull a single module manually (e.g. `opm-simulators`):

```bash
git subtree pull --prefix=opm-simulators opm-simulators master --squash
```

### Pushing local changes back to an upstream

If you have modified files inside a subtree prefix and want to contribute the changes upstream:

```bash
git subtree push --prefix=opm-common opm-common <branch-name>
```

This creates a branch on the remote that contains only the commits affecting that prefix.

---

## Repository layout

```
opm_combined/
├── CMakeLists.txt       # Top-level CMake: builds all three modules in dependency order
├── update.sh            # Helper script to pull latest upstream changes for all subtrees
├── opm-common/          # git subtree – OPM common utilities and Eclipse I/O
├── opm-grid/            # git subtree – OPM grid library (DUNE-based)
└── opm-simulators/      # git subtree – OPM Flow reservoir simulator
```

The top-level `CMakeLists.txt` adds the three modules as CMake subdirectories and declares the inter-module dependencies:

```
opm-common  →  opm-grid  →  opm-simulators
```

---

## Further resources

- OPM home page: https://opm-project.org/
- OPM Flow manual: https://opm-project.org/?page_id=955
- Dependency list: https://opm-project.org/?page_id=239
- Issue tracker (opm-simulators): https://github.com/OPM/opm-simulators/issues
