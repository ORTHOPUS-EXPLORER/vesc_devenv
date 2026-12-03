# Firmware build image (public, published by ORTHOPUS-EXPLORER/vesc_firmware): source of the
# arm-none-eabi-gcc toolchain, so both images always build the firmware with the same compiler.
ARG VESC_FIRMWARE_IMAGE=ghcr.io/orthopus-explorer/vesc_firmware:latest
FROM ${VESC_FIRMWARE_IMAGE} AS vesc_firmware

FROM ubuntu:22.04

# Links the GHCR package to this repository (better identification)
LABEL org.opencontainers.image.source="https://github.com/ORTHOPUS-EXPLORER/vesc_devenv" \
      org.opencontainers.image.description="VESC development environment" \
      org.opencontainers.image.vendor="ORTHOPUS-EXPLORER"

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Europe/Paris

# Single layer: update + install + cleanup, so the apt cache never ends up in the image.
RUN apt-get update && apt-get install -y --no-install-recommends \
        # --- dev tools ---
        vim \
        tmux \
        can-utils \
        tzdata \
        # --- vesc_firmware build (make arm_sdk_install uses wget + tar -xj) ---
        build-essential \
        git \
        openssh-client \
        ca-certificates \
        wget \
        bzip2 \
        # --- vesc_tool build: Qt5 modules from vesc_tool.pro ---
        qtbase5-dev \
        qtbase5-private-dev \
        qttools5-dev-tools \
        qtquickcontrols2-5-dev \
        libqt5svg5-dev \
        libqt5serialport5-dev \
        libqt5serialbus5-dev \
        qtconnectivity5-dev \
        qtpositioning5-dev \
        libqt5gamepad5-dev \
        # --- vesc_tool runtime: QML modules imported by the .qml files ---
        qml-module-qtqml-models2 \
        qml-module-qtquick2 \
        qml-module-qtquick-window2 \
        qml-module-qtquick-layouts \
        qml-module-qtquick-controls \
        qml-module-qtquick-controls2 \
        qml-module-qtquick-templates2 \
        qml-module-qtquick-dialogs \
        qml-module-qtquick-extras \
        qml-module-qtgraphicaleffects \
        qml-module-qt-labs-folderlistmodel \
        qml-module-qt-labs-platform \
        qml-module-qt-labs-settings \
        # --- GUI over X11 ---
        libgl-dev \
        libgl1-mesa-dri \
        libxcb-xinerama0 \
    && ln -fs /usr/share/zoneinfo/$TZ /etc/localtime \
    && rm -rf /var/lib/apt/lists/* \
    # Sources are mounted from the host with another owner: let git read them (git hash embedded in the firmware)
    && git config --system --add safe.directory '*'

# --- vesc_firmware build: ARM toolchain (gcc-arm-none-eabi 7-2018-q2) taken from the firmware image.
COPY --from=vesc_firmware /opt/gcc-arm /opt/gcc-arm
ENV PATH=/opt/gcc-arm/bin:$PATH

WORKDIR /src
