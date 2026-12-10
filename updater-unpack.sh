#! /sbin/sh

FS_ARC="/data/sailfishos-rootfs.tar.bz2"
FS_DST="/data/.stowaways/sailfishos"

rm -rf $FS_DST
mkdir -p $FS_DST
tar --numeric-owner -xvjf $FS_ARC -C $FS_DST
EXIT=$?

rm $FS_ARC

# Optionally flash a custom boot logo shipped in the rootfs (e.g. MTK "logo"
# partition). Skipped when the image or the partition does not exist.
LOGO_IMG="$FS_DST/boot/logo-sfos.img"
if [ $EXIT -eq 0 ] && [ -f "$LOGO_IMG" ]; then
    for LOGO_PART in /dev/block/bootdevice/by-name/logo \
                     /dev/block/platform/*/by-name/logo \
                     /dev/block/platform/*/*/by-name/logo; do
        [ -b "$LOGO_PART" ] && break
    done
    if [ -b "$LOGO_PART" ]; then
        echo "Flashing boot logo to $LOGO_PART ..."
        dd if="$LOGO_IMG" of="$LOGO_PART" bs=4096 && sync || echo "Failed to flash boot logo, ignoring"
    else
        echo "No logo partition found, skipping boot logo"
    fi
fi

exit $EXIT
