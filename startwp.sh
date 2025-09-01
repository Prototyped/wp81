#!/bin/bash

set -euxo pipefail

trap "rm -f $HOME/.Xauthority-wp81.$$" EXIT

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

host_part="${DISPLAY%:*}"
display_number="${DISPLAY##*:}"
display_number="${display_number%.*}"

declare -a unix_socket_args
if [[ -z "$host_part" ]]
then
    unix_socket_args=("-v/tmp/.X11-unix/X${display_number}:/tmp/.X11-unix/X${display_number}")
else
    unix_socket_args=()
fi

declare -a xauthority_args
if [[ -n "${XAUTHORITY-}" ]]
then
    cp "$XAUTHORITY" "$HOME/.Xauthority-wp81.$$"
    xauthority_args=(-eXAUTHORITY="/home/docker/.Xauthority-wp81.$$")
else
    xauthority_args=()
fi

docker run --rm --name=wp81 --privileged --init \
       "${xauthority_args[@]}" \
       -eDISPLAY="${DISPLAY%$HOME/}" \
       -itv "${HOME}:/home/docker" \
       "${unix_socket_args[@]}" \
       ghcr.io/prototyped/wp81:latest
