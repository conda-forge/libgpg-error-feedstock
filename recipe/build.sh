#!/usr/bin/env bash
# cp $BUILD_PREFIX/share/libtool/build-aux/config.* ./build-aux

set -e -o pipefail -x

if [[ $CONDA_BUILD_CROSS_COMPILATION == 1 && $target_platform == osx-arm64 ]]; then
	# Get an updated config.sub and config.guess
	cp -v $BUILD_PREFIX/share/gnuconfig/config.* ./build-aux
	cp src/syscfg/lock-obj-pub.aarch64-apple-darwin.h src/syscfg/lock-obj-pub.darwin20.0.0.h
fi

if [[ "$target_platform" == "win-64" ]]; then
	# build.bat only ran the .bat activation scripts, which set few variables;
	# source the bash ones of the m2w64 toolchain to get CFLAGS, LDFLAGS, ...
	set +ex
	for f in "${BUILD_PREFIX}"/etc/conda/activate.d/*.sh; do source "$f"; done
	set -ex
	# windres receives CPPFLAGS and does not understand -O2 (--output-format)
	# or -isystem (-i is --input).
	CPPFLAGS="${CPPFLAGS//-O2/}"
	export CPPFLAGS="${CPPFLAGS//-isystem /-I}"
	# Build a MinGW-w64 DLL into %LIBRARY_PREFIX% (same approach as gmp-feedstock).
	export PREFIX=${PREFIX}/Library
	./configure --prefix=$PREFIX \
		--host=$CONDA_TOOLCHAIN_HOST \
		--enable-shared \
		--disable-static \
		--disable-nls \
		--disable-doc \
		--enable-install-gpg-error-config \
		|| (cat config.log; exit 1)
else
	autoreconf -if
	./configure --prefix=$PREFIX
fi

make -j${CPU_COUNT}
make install

if [[ "$target_platform" == "win-64" ]]; then
	# Generate an MSVC import library for the MinGW DLL.
	gendef $PREFIX/bin/libgpg-error-0.dll
	$CONDA_TOOLCHAIN_HOST-dlltool -d libgpg-error-0.def -D libgpg-error-0.dll -l $PREFIX/lib/gpg-error.lib
fi

if [[ $CONDA_BUILD_CROSS_COMPILATION != 1 && $target_platform != osx-arm64 ]]; then
	make -v -v -v check
fi
