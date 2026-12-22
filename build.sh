#!/bin/bash
set -ex
if [ ! -d bash-scripts ]; then
	git submodule update --init --recursive
fi
source bash-scripts/helpers.sh
run_shfmt_and_shellcheck ./*.sh
if [ ! -d ioq3 ]; then
	git clone https://github.com/ioquake/ioq3.git
fi
docker_setup "ioquake3-appimage"
dockerfile_create
dockerfile_appimage
cat >>"$DOCKERFILE" <<'EOF'
RUN set -ex \
    && apt-get update \
    && apt-get dist-upgrade -y \
    && apt-get install -y --no-install-recommends \
        libncurses-dev \
        libcurl4-gnutls-dev \
        libjpeg-dev \
        libopenal-dev \
        libopus-dev \
        libopusfile-dev \
        libsdl2-dev \
        libvorbis-dev \
        libgl1 \
        unzip \
        wget \
    && apt-get clean \
    && rm -rf /var/cache/apt/archives/* /var/lib/apt/lists/*
EOF
dockerfile_switch_to_user
cat >>"$DOCKERFILE" <<EOF
WORKDIR /work
COPY --chown="\$USER":"\$USER" ioq3 /work/ioq3
EOF
cat >>"$DOCKERFILE" <<'EOF'
RUN set -ex \
    && cd ioq3 \
    && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build -j$(nproc)
RUN set -ex \
    ls -al ioq3/build/
RUN set -ex \
    && mkdir -p /work/AppDir \
    && mkdir -p /work/AppDir/baseq3 \
    && mkdir -p /work/AppDir/missionpack \
    && cp ioq3/misc/quake3.svg /work/AppDir \
    && cp ioq3/build/Release/ioquake3 /work/AppDir \
    && cp ioq3/build/Release/ioq3ded /work/AppDir \
    && cp ioq3/build/Release/*.so /work/AppDir \
    && cp ioq3/build/Release/baseq3/*.so /work/AppDir/baseq3 \
    && cp ioq3/build/Release/missionpack/*.so /work/AppDir/missionpack
COPY ioquake3.desktop /work/AppDir/ioquake3.desktop
COPY eula.txt /work/AppDir/eula.txt
RUN set -ex \
    && wget -q https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 -O /work/runtime-x86_64 \
    && chmod +x /work/runtime-x86_64 \
    && export LD_LIBRARY_PATH=/work/AppDir/usr/lib/ ; find /work/AppDir/ -type f -executable -exec ldd {} \; | grep "not found" | true \
    && ./appimagetool-x86_64.AppImage --appimage-extract-and-run --runtime-file /work/runtime-x86_64 AppDir \
    && mkdir -p /work/ioquake3 \
    && cp ioquake3-x86_64.AppImage /work/ioquake3
RUN set -ex \
    && wget https://files.ioquake3.org/quake3-latest-pk3s.zip
RUN set -ex \
    && unzip quake3-latest-pk3s.zip \
    && mkdir -p /work/ioquake3/baseq3 \
    && cp quake3-latest-pk3s/baseq3/* /work/ioquake3/baseq3 \
    && mkdir -p /work/ioquake3/missionpack  \
    && cp quake3-latest-pk3s/missionpack/* /work/ioquake3/missionpack
RUN set -ex \
    && wget https://ftp.gwdg.de/pub/misc/ftp.idsoftware.com/idstuff/quake3/linux/linuxq3ademo-1.11-6.x86.gz.sh
RUN set -ex \
    && bash linuxq3ademo-1.11-6.x86.gz.sh -target demo || true \
    && cp demo/demoq3/pak0.pk3 /work/ioquake3/baseq3 \
    && chmod 644 ioquake3/baseq3/*
RUN set -ex \
    && tar cvzf ioquake3.tgz ioquake3
RUN ls -al ioquake3/baseq3
EOF
cp -f ioquake3.desktop "$(dirname "$DOCKERFILE")"
cp -f eula.txt "$(dirname "$DOCKERFILE")"
cp -f AppRun "$(dirname "$DOCKERFILE")"
# Sync the local ioq3 checkout into the docker build context (build cache friendly).
# Done here instead of patching the shared bash-scripts submodule.
if [ -d ioq3 ]; then
	mkdir -p "$(dirname "$DOCKERFILE")/ioq3"
	rsync -a --delete --exclude build/ ioq3/ "$(dirname "$DOCKERFILE")/ioq3/"
fi
docker_build_image_and_create_volume
mkdir -p release
if [ $# -eq 0 ]; then
	$DOCKER_RUN_I cp ioquake3.tgz /mnt/release
	$DOCKER_RUN_I cp quake3-latest-pk3s.zip /mnt/release
	$DOCKER_RUN_I cp linuxq3ademo-1.11-6.x86.gz.sh /mnt/release
else
	$DOCKER_RUN_I "$@"
fi
