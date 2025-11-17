#!/bin/sh

set -u
set -e

BOARD_DIR="$(dirname $0)"

# Copy additional config files
mkdir -p ${BINARIES_DIR}/rpi-firmware
cp ${BOARD_DIR}/cmdline.txt ${BINARIES_DIR}/rpi-firmware/cmdline.txt

# Create modules-load configuration
mkdir -p ${TARGET_DIR}/etc/modules-load.d
cat > ${TARGET_DIR}/etc/modules-load.d/uvc.conf << EOF
dwc2
libcomposite
EOF

# Create UVC gadget systemd service
mkdir -p ${TARGET_DIR}/etc/systemd/system
cat > ${TARGET_DIR}/etc/systemd/system/uvc-gadget.service << EOF
[Unit]
Description=UVC Gadget Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/uvc-gadget -c 0 -u /dev/video0
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# Enable the service
ln -sf /etc/systemd/system/uvc-gadget.service ${TARGET_DIR}/etc/systemd/system/multi-user.target.wants/uvc-gadget.service 2>/dev/null || true
