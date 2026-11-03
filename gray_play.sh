#!/bin/bash

if [[ $# -ne 2 ]]; then
    >&2 echo "Usage: $0 <width> <height>"
    exit 1
fi

ffplay -hide_banner -loglevel error -autoexit -f rawvideo -video_size ${1}x${2} -pixel_format gray -
