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

mkdir -p $build
objs=()
for src in c/common/*.c c/dec/*.c; do
	obj="$build/$(echo "$src" | tr '/' '_').o"
	$CC -O2 -fPIC -Ic/include -c "$src" -o "$obj"
	objs+=("$obj")
done

$AR rcs "$build/libbrotlidec.a" "${objs[@]}"
$RANLIB "$build/libbrotlidec.a"

mkdir -p "$prefix_dir/lib/pkgconfig" "$prefix_dir/include/brotli"
cp "$build/libbrotlidec.a" "$prefix_dir/lib/"
cp c/include/brotli/*.h "$prefix_dir/include/brotli/"

cat > "$prefix_dir/lib/pkgconfig/libbrotlidec.pc" <<EOF
prefix=/usr/local
exec_prefix=\${prefix}
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: libbrotlidec
Description: Brotli decoder library
Version: $v_brotli
Libs: -L\${libdir} -lbrotlidec
Cflags: -I\${includedir}
EOF
