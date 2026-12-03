#!/bin/bash
set +x

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
PYPROJECT_FILE=$SCRIPT_DIR/../pyproject.toml

Pin()
{
    local version="$1"
    # Replace branch = "..." or tag = "..." with tag = "<version>" on the django-ansible-base line
    perl -p -i -e 's/(django-ansible-base\s*=\s*\{[^}]*?)(?:branch|tag)\s*=\s*"[^"]*"/${1}tag = "'"$version"'"/' "$PYPROJECT_FILE"
}

Current()
{
    # Extract the branch or tag value from the django-ansible-base source line
    perl -nE 'say $1 if /django-ansible-base\s*=.*?(?:branch|tag)\s*=\s*"([^"]*)"/' "$PYPROJECT_FILE"
}

Help()
{
   echo ""
   echo "Help:"
   echo ""
   echo "Interact with django-ansible-base in $PYPROJECT_FILE [tool.uv.sources]."
   echo "By default, output the current django-ansible-base pinned version."
   echo
   echo "Syntax: $0 [-s|h|v]"
   echo "options:"
   echo "s     Set django-ansible-base version to pin to."
   echo "h     Print this Help."
   echo "v     Verbose mode."
   echo
}

if [ $# -eq 0 ]; then
    Current
    exit
fi

DESIRED_VERSION=''
while getopts ":hs:" option; do
   case $option in
      h)
         Help
         exit
         ;;
      s)
         DESIRED_VERSION=$OPTARG;;
      :)
         echo "Option -${OPTARG} requires an argument."
         Help
         exit 1
         ;;
     \?)
         echo "Error: Invalid option"
         echo ""
         Help
         exit;;
   esac
done

if [ -n "$DESIRED_VERSION" ]; then
    Pin "$DESIRED_VERSION"
    Current
fi
