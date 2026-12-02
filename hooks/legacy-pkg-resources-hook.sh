# setuptools >= 81 no longer ships pkg_resources, but many older sdists still
# import it from setup.py (typically for pkg_resources.parse_version).
# When the build environment lacks pkg_resources and the source's top-level
# build scripts reference it, put a setuptools that still provides it first on
# PYTHONPATH for the build only. Runtime closures are unaffected.
# Set `forceLegacySetuptools` to always use it (e.g. for builds that rely on
# distutils APIs that setuptools >= 81 removed).
poetry2nix-legacy-pkg-resources-hook() {
    if [ -n "${dontUseLegacyPkgResources-}" ]; then
        return
    fi

    if [ -n "${forceLegacySetuptools-}" ]; then
        echo "Executing poetry2nix-legacy-pkg-resources-hook (forced)"
        export PYTHONPATH="@setuptoolsPath@${PYTHONPATH:+:$PYTHONPATH}"
        return
    fi

    if @pythonInterpreter@ -c 'import pkg_resources' >/dev/null 2>&1; then
        return
    fi

    if find . -maxdepth 2 -name '*.py' -exec grep -l 'pkg_resources' {} + 2>/dev/null | grep -q .; then
        echo "Executing poetry2nix-legacy-pkg-resources-hook"
        export PYTHONPATH="@setuptoolsPath@${PYTHONPATH:+:$PYTHONPATH}"
    fi
}

preBuildHooks+=(poetry2nix-legacy-pkg-resources-hook)
