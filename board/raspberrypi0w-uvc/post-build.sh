#!/bin/sh

set -u
set -e

BOARD_DIR="$(dirname $0)"

# Copy additional config files
mkdir -p ${BINARIES_DIR}/rpi-firmware
cp ${BOARD_DIR}/cmdline.txt ${BINARIES_DIR}/rpi-firmware/cmdline.txt

# Create modules-load configuration for modprobe
mkdir -p ${TARGET_DIR}/etc/modules-load.d
cat > ${TARGET_DIR}/etc/modules-load.d/uvc.conf << EOF
dwc2
libcomposite
EOF

# Create BusyBox init script for UVC gadget setup
mkdir -p ${TARGET_DIR}/etc/init.d
cat > ${TARGET_DIR}/etc/init.d/S99uvc-gadget << 'EOF'
#!/bin/sh

case "$1" in
  start)
    echo "Starting UVC gadget setup..."
    # Load modules
    modprobe dwc2
    modprobe libcomposite
    # Setup UVC gadget
    /usr/local/bin/setup-uvc-gadget.sh &
    # Start uvc-gadget daemon
    sleep 2
    /usr/bin/uvc-gadget -c 0 -u /dev/video0 &
    ;;
  stop)
    echo "Stopping UVC gadget..."
    killall uvc-gadget 2>/dev/null || true
    ;;
  restart|reload)
    "$0" stop
    "$0" start
    ;;
  *)
    echo "Usage: $0 {start|stop|restart}"
    exit 1
esac

exit 0
EOF

# Make init script executable
chmod +x ${TARGET_DIR}/etc/init.d/S99uvc-gadget
