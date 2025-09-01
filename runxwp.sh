#!/bin/bash

set -eux

PATH=${PATH}:/usr/X11R6/bin

export PATH

if [ -z "${DISPLAY-}" ]
then
    echo DISPLAY must be set. 1>&2
    exit 1
fi

host_part="${DISPLAY%:*}"
display_number=":${DISPLAY##*:}"

if [ -n "$host_part" ]
then
    xauth list | while read -r display magic_cookie_token magic_cookie
    do
        this_host_part="${display%/unix*}"
        this_display_number=":${display##*:}"
        if [ "$host_part" = "$this_host_part" ] && [ "$display_number" = "$this_display_number" ]
        then
            xauth add "$DISPLAY" . "$magic_cookie"
        fi
    done
fi

xwp
