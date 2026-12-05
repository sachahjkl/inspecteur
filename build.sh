#!/usr/bin/env bash
# Shortcut: ./build.sh [debug|release] is inspecteurtool build.
# Every other step: ./build/inspecteurtool <command> (help lists them).
cd "$(dirname "$0")" && mkdir -p build && formula build --emit-obj --collection trame=ext/gui_toolkit/src --collection vendor=ext/gui_toolkit/vendor tools/inspecteurtool -o build/inspecteurtool.o && cc -no-pie build/inspecteurtool.o -lm -ldl -lpthread -o build/inspecteurtool && rm -f build/inspecteurtool.o && exec ./build/inspecteurtool build "$@"
