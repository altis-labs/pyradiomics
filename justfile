_default:
    @just --list

# Prints notes
notes:
    #!/usr/bin/env -S uv run --script
    from rich import print
    print("""
    [blue bold]---- Dec 12, 2025 -- [/blue bold]
    - As of current, the original pyradiomics repo is not well maintained
    - We forked the repo so that we could build wheels and make them available via GitHub
    - The following changes were made:
      - Add Dockerfile.build_wheels and related justfile + build recipes (see
      - Tighten pyproject and add additional dependencies + uv.lock
      - Tighten numpy requirement to be < 2.0
    ---
    Once built, the wheels are manually uploaded to the associated GitHub release.
    The wheels are linked via URL to the appropriate project.
    ---
    Regarding building wheels:
    - "_build-local-wheel" is mostly intended for local macOS arm64 usage
    """)

_build-local-wheel:
    @uv run pip install build
    @uv run python -m build --wheel

_build-wheel platform:
    #!/usr/bin/env bash
    set -e

    # Build the wheel in Docker
    docker build --platform {{ platform }} -t pyradiomics-builder -f Dockerfile.build-wheel .

    # Create a temporary container and copy the wheel out
    CONTAINER_ID=$(docker create pyradiomics-builder)
    docker cp ${CONTAINER_ID}:/build/dist/. ./dist/
    docker rm ${CONTAINER_ID}

    echo "Wheel built successfully and saved to ./dist/"
    ls -lh ./dist/*.whl

# Build wheels.
build-wheels:
    @just _build-wheel linux/amd64

    @just _build-local-wheel
