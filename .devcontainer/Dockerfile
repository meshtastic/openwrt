# Same base image selection as openwrt/gh-action-sdk, which CI builds with.
ARG CONTAINER=ghcr.io/openwrt/sdk
ARG ARCH=x86_64-main

# OpenWrt only publishes amd64 SDK images, so ARM hosts must emulate.
FROM --platform=linux/amd64 $CONTAINER:$ARCH
