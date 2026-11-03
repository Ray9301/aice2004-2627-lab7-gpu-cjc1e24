#!/bin/bash

ffmpeg -hide_banner -loglevel error -i data/big_buck_bunny_scene_720x432.mp4 -pix_fmt gray  -vcodec rawvideo -f rawvideo   -
