#!/bin/sh
set -ue

requirements="$(readlink -f ./requirements.txt)"
requirements_dev="$(readlink -f ./requirements_dev.txt)"
repo_root="$(readlink -f ..)"

uv_lock="uv lock --directory ${repo_root}"
uv_export="uv export --no-hashes --no-header --frozen --no-emit-project --directory ${repo_root}"

generate_requirements() {
  ${uv_lock}
  ${uv_export} --no-dev --output-file "${requirements}"
}

generate_requirements_dev() {
  ${uv_lock}
  ${uv_export} --extra dev --output-file "${requirements_dev}"
}

main() {
  local command="${1:-}"

  case "${command}" in
    "run")
      NEEDS_HELP=0
      generate_requirements
    ;;
    "dev")
      NEEDS_HELP=0
      generate_requirements_dev
    ;;
    "upgrade")
      NEEDS_HELP=0
      uv_lock="${uv_lock} --upgrade"
      generate_requirements
    ;;
    "help")
      NEEDS_HELP=1
    ;;
    *)
      echo "" >&2
      echo "ERROR: Parameter ${command} not valid" >&2
      echo "" >&2
      NEEDS_HELP=1
    ;;
  esac

  if [[ "$NEEDS_HELP" == "1" ]] ; then
    echo "This script generates requirements.txt from pyproject.toml using uv"
    echo ""
    echo "Usage: $0 [run|upgrade|dev]"
    echo ""
    echo "Commands:"
    echo "help      Print this message"
    echo "run       Lock and export requirements (respecting existing pins)"
    echo "upgrade   Upgrade all dependencies to latest versions"
    echo "dev       Lock and export development requirements"
    echo ""
    exit
  fi

  return 0
}

# set EVAL=1 in case you want to source this script
test "${EVAL:-0}" -eq "1" || main "${1:-}"
