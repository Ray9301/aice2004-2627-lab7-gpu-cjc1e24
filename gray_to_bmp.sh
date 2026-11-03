#!/bin/bash

if [[ $# -ne 2 ]]; then
    >&2 echo "Usage: $0 <width> <height>"
    exit 1
fi

# This is deliberately using a deprecated command - you can fix the warning message if you wish.
# Uses '-' to indicate stdin and stdout
convert -size ${1}x${2} -depth 8 gray:- -
