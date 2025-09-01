#!/bin/bash

set -euxo pipefail

if [[ -z "${XAUTHORITY-}" ]] && [[ -f "$HOME/.Xauthority" ]]
then
    XAUTHORITY="$HOME/.Xauthority"
    export XAUTHORITY
fi

if [[ -z "${DISPLAY-}" ]]
then
    echo DISPLAY must be set. 1>&2
    exit 1
fi

declare -a xauthority_args
if [[ -n "${XAUTHORITY-}" ]]
then
    if [[ "${XAUTHORITY}" == "$HOME/"* ]]
    then
        xauthority_args=(-eXAUTHORITY="${XAUTHORITY##$HOME/}")
    else
        xauthority_args=(-eXAUTHORITY="$XAUTHORITY")
    fi
else
    xauthority_args=()
fi

docker run --rm --name=wp81 --privileged --init \
       "${xauthority_args[@]}" \
       -eDISPLAY="${DISPLAY%$HOME/}" \
       -itv "${HOME}:/home/docker" \
       ghcr.io/prototyped/wp81:latest
