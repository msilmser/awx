# Dependency Management

Dependencies are declared in `pyproject.toml` and managed with [`uv`](https://docs.astral.sh/uv/)
for both resolution and installation.

- **Runtime deps:** `[project.dependencies]` in `pyproject.toml`
- **Dev deps:** `[project.optional-dependencies.dev]` in `pyproject.toml`
- **Git-sourced deps:** `[tool.uv.sources]` in `pyproject.toml` (overrides PyPI with git repos)
- **Lockfile:** `uv.lock` (cross-platform, deterministic)
- **Exported for pip:** `requirements.txt` (generated from `uv.lock` via `uv export`)
- **Installation:** `uv pip install` (used by the Makefile and Dockerfile)

## How To Use

### Upgrading or Adding Select Libraries

Modify `pyproject.toml`, then run:

`./updater.sh run`

This runs `uv lock` and exports a pip-compatible `requirements.txt`.

#### Upgrading Unpinned Dependency

If you require a new version of a dependency that does not have a pinned version
for a fix or feature, pin a minimum version in `pyproject.toml` and run `./updater.sh run`. For example,
replace `"asgi-amqp"` with `"asgi-amqp>=1.1.4"`, and consider leaving a comment.

Then next time that a general upgrade is performed, the minimum version specifiers
can be removed, because `uv.lock` is upgraded to latest.

### Upgrading Dependencies

You can upgrade all dependencies to their latest versions by running:

`./updater.sh upgrade`

### Updating Dev Requirements

`./updater.sh dev`

## Git-Sourced Dependencies

Some dependencies are installed from git repos instead of PyPI. These are declared
in `[tool.uv.sources]` in `pyproject.toml`. The resolver fetches them from git and
pins them to commit SHAs in `uv.lock`. The exported `requirements.txt` includes
them as `pkg @ git+https://...@SHA` lines, which pip can install directly.

## Licenses and Source Files

If any library has a change to its license with the upgrade, then the license for that library
inside of `licenses` needs to be updated.

For libraries that have source distribution requirements (LGPL as an example),
a tarball of the library is kept along with the license.
To download the PyPI tarball, you can run this command:

```
pip download <pypi library name> -d licenses/ --no-binary :all: --no-deps
```

Make sure to delete the old tarball if it is an upgrade.

## UPGRADE BLOCKERs

Anything pinned in `pyproject.toml` involves additional manual work in
order to upgrade. Some information related to that work is outlined here.

### pip, setuptools and setuptools_scm, wheel, cython

These are build/bootstrap dependencies managed via `VENV_BOOTSTRAP` in the Makefile
and `[build-system.requires]` in `pyproject.toml`. If modifying these, make sure
testing with the offline build is performed to confirm they are functionally working.

Verify ansible-runner's build dependency doesn't conflict with the changes made.

### OPA-python-client
OPA-python-client v2.0.3+ requires urllib3 v2.5.0+ but has other compatibility issues that need investigation.

## djangorestframework
Upgrading to 3.16.1 introduced errors on the tests around CredentialInputSource. We have several
fields on that model set to default=null but in the serializer they're set to required: true which causes
a conflict.
