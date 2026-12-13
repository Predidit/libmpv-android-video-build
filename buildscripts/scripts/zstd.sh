#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf $build
	exit 0
else
	exit 255
fi

unset CC CXX # meson wants these unset

meson setup $build build/meson --cross-file "$prefix_dir"/crossfile.txt \
	-Dlegacy_level=0 -Ddebug_level=0 \
	-Dbin_programs=false -Dbin_tests=false -Dbin_contrib=false \
	-Dmulti_thread=disabled -Dzlib=disabled -Dlzma=disabled -Dlz4=disabled
ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install
