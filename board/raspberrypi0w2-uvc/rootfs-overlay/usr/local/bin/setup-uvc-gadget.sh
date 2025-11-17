#!/bin/sh

# UVC Gadget setup script
# This script configures the USB gadget for UVC (USB Video Class)

CONFIGFS_DIR="/sys/kernel/config"
GADGET_DIR="${CONFIGFS_DIR}/usb_gadget/uvc"
UDC_DEVICE=$(ls /sys/class/udc | head -n1)

# Function to cleanup on exit
cleanup() {
    echo "Cleaning up UVC gadget..."
    [ -d "${GADGET_DIR}/configs/c.1/uvc.0" ] && rm -f "${GADGET_DIR}/configs/c.1/uvc.0"
    [ -d "${GADGET_DIR}/configs/c.1/strings/0x409" ] && rmdir "${GADGET_DIR}/configs/c.1/strings/0x409"
    [ -d "${GADGET_DIR}/configs/c.1" ] && rmdir "${GADGET_DIR}/configs/c.1"
    [ -d "${GADGET_DIR}/functions/uvc.0" ] && rmdir "${GADGET_DIR}/functions/uvc.0"
    [ -d "${GADGET_DIR}/strings/0x409" ] && rmdir "${GADGET_DIR}/strings/0x409"
    [ -d "${GADGET_DIR}" ] && rmdir "${GADGET_DIR}"
}

# Mount configfs if not already mounted
if ! mount | grep -q configfs; then
    mount -t configfs none "${CONFIGFS_DIR}"
fi

# Remove any existing gadget configuration
if [ -d "${GADGET_DIR}" ]; then
    cleanup
fi

# Create gadget
mkdir -p "${GADGET_DIR}"
cd "${GADGET_DIR}"

# USB Device Descriptor
echo 0x1d6b > idVendor  # Linux Foundation
echo 0x0104 > idProduct # Multifunction Composite Gadget
echo 0x0100 > bcdDevice # v1.0.0
echo 0x0200 > bcdUSB    # USB 2.0

# Device strings
mkdir -p strings/0x409
echo "fedcba9876543210" > strings/0x409/serialnumber
echo "Raspberry Pi" > strings/0x409/manufacturer
echo "Pi Zero 2 UVC Camera" > strings/0x409/product

# Configuration
mkdir -p configs/c.1
mkdir -p configs/c.1/strings/0x409
echo "UVC" > configs/c.1/strings/0x409/configuration
echo 500 > configs/c.1/MaxPower

# UVC Function
mkdir -p functions/uvc.0
mkdir -p functions/uvc.0/control/header/h
mkdir -p functions/uvc.0/streaming/uncompressed/u/360p
mkdir -p functions/uvc.0/streaming/mjpeg/m/720p
mkdir -p functions/uvc.0/streaming/header/h

# Set streaming parameters
cat <<EOF > functions/uvc.0/streaming/uncompressed/u/360p/dwFrameInterval
666666
1000000
5000000
EOF

echo 640 > functions/uvc.0/streaming/uncompressed/u/360p/wWidth
echo 360 > functions/uvc.0/streaming/uncompressed/u/360p/wHeight
echo 460800 > functions/uvc.0/streaming/uncompressed/u/360p/dwMaxVideoFrameBufferSize
echo 18432000 > functions/uvc.0/streaming/uncompressed/u/360p/dwMinBitRate
echo 55296000 > functions/uvc.0/streaming/uncompressed/u/360p/dwMaxBitRate

cat <<EOF > functions/uvc.0/streaming/mjpeg/m/720p/dwFrameInterval
666666
1000000
5000000
EOF

echo 1280 > functions/uvc.0/streaming/mjpeg/m/720p/wWidth
echo 720 > functions/uvc.0/streaming/mjpeg/m/720p/wHeight
echo 1843200 > functions/uvc.0/streaming/mjpeg/m/720p/dwMaxVideoFrameBufferSize
echo 29491200 > functions/uvc.0/streaming/mjpeg/m/720p/dwMinBitRate
echo 29491200 > functions/uvc.0/streaming/mjpeg/m/720p/dwMaxBitRate

# Link formats to streaming header
ln -s functions/uvc.0/streaming/uncompressed/u functions/uvc.0/streaming/header/h/u
ln -s functions/uvc.0/streaming/mjpeg/m functions/uvc.0/streaming/header/h/m

# Link headers
ln -s functions/uvc.0/streaming/header/h functions/uvc.0/streaming/class/fs/h
ln -s functions/uvc.0/streaming/header/h functions/uvc.0/streaming/class/hs/h
ln -s functions/uvc.0/control/header/h functions/uvc.0/control/class/fs/h
ln -s functions/uvc.0/control/header/h functions/uvc.0/control/class/ss/h

# Link function to configuration
ln -s functions/uvc.0 configs/c.1/

# Enable gadget
echo "${UDC_DEVICE}" > UDC

echo "UVC Gadget configured successfully!"
