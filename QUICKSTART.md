# Quick Start Guide

## Prerequisites Checklist
- [ ] Linux build machine (or WSL2)
- [ ] At least 8GB free disk space
- [ ] Raspberry Pi Zero 2 W
- [ ] Raspberry Pi Camera Module (v1, v2, or HQ)
- [ ] MicroSD card (8GB minimum, 16GB recommended)
- [ ] Micro USB cable (data capable, not power-only)

## Step-by-Step Build Instructions

### 1. Install Build Dependencies

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install -y build-essential git libssl-dev libncurses-dev \
    bc cpio rsync wget python3 unzip file
```

**Fedora:**
```bash
sudo dnf install -y gcc gcc-c++ make git openssl-devel ncurses-devel \
    bc cpio rsync wget python3 unzip file
```

**Arch Linux:**
```bash
sudo pacman -S --needed base-devel git openssl ncurses bc cpio rsync wget \
    python unzip file
```

### 2. Download Buildroot

```bash
cd ~
wget https://buildroot.org/downloads/buildroot-2024.11.tar.gz
tar xzf buildroot-2024.11.tar.gz
cd buildroot-2024.11
```

**Note for older Buildroot 2024.02:** If using 2024.02, you may encounter GCC compatibility issues. Apply this fix:
```bash
cd buildroot-2024.02
sed -i '/$(eval $(host-autotools-package))/i HOST_M4_CONF_ENV = gl_cv_warn_c__Werror=no CFLAGS="-O2 -Wno-implicit-function-declaration -Wno-int-conversion"' package/m4/m4.mk
make host-m4-dirclean
```

### 3. Copy Project Files

```bash
# Copy configuration files from this project
# Replace with the actual path to your project directory

# For bash/zsh:
PROJECT_PATH="$HOME/Documents/Github/PP libcam"
cp -r "$PROJECT_PATH/board/raspberrypi0w2-uvc" board/
cp -r "$PROJECT_PATH/configs/rpi0w2_uvc_defconfig" configs/
cp -r "$PROJECT_PATH/package/uvc-gadget" package/

# For fish shell:
set PROJECT_PATH "$HOME/Documents/Github/PP libcam"
cp -r "$PROJECT_PATH/board/raspberrypi0w2-uvc" board/
cp -r "$PROJECT_PATH/configs/rpi0w2_uvc_defconfig" configs/
cp -r "$PROJECT_PATH/package/uvc-gadget" package/
```

### 4. Register UVC Gadget Package

Add this line to `package/Config.in` (in the "Hardware handling" section):

```
source "package/uvc-gadget/Config.in"
```

### 5. Load Configuration

```bash
make rpi0w2_uvc_defconfig
```

### 6. Build

```bash
make -j$(nproc)
```

**Build time:** 30-90 minutes (depending on your CPU and internet speed)

### 7. Flash SD Card

```bash
# Find your SD card device (be careful!)
lsblk

# Flash the image (replace /dev/sdX with your SD card device)
sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M status=progress conv=fsync

# Safely eject
sudo eject /dev/sdX
```

## Hardware Setup

### Camera Connection
1. Locate the CSI connector on the Pi Zero 2 W (between USB ports and HDMI)
2. Pull up the black clip gently
3. Insert the camera ribbon cable (contacts facing the PCB)
4. Push down the black clip to secure

### USB Connection
⚠️ **IMPORTANT:** Use the **USB** port (middle port), NOT the PWR port!

```
    [PWR]  [USB]  [HDMI]
           ^^^^^ 
      Use this one!
```

## First Boot

1. Insert the SD card into the Pi Zero 2 W
2. Connect the USB cable from the Pi's **USB port** to your computer
3. Wait ~30 seconds for boot
4. The Pi should appear as a USB camera device

## Testing

### Linux
```bash
# Check if device appears
ls -l /dev/video*

# Test with VLC
vlc v4l2:///dev/video0

# Or with ffplay
ffplay /dev/video0
```

### Windows
1. Open "Camera" app
2. The Pi should appear as "Pi Zero 2 UVC Camera"

### macOS
1. Open "Photo Booth" or "QuickTime Player"
2. Select "Pi Zero 2 UVC Camera" as the camera source

## Troubleshooting

### Device Not Appearing

**Check modules are loaded:**
```bash
# SSH into the Pi (if network is configured) or connect serial console
lsmod | grep dwc2
lsmod | grep libcomposite
```

**Check UDC status:**
```bash
cat /sys/class/udc/*/state
# Should show "configured"
```

**Verify ConfigFS:**
```bash
ls /sys/kernel/config/usb_gadget/uvc/
```

### No Video Stream

**Test camera directly:**
```bash
# On the Pi (via SSH or serial)
v4l2-ctl --list-devices
libcamera-hello --list-cameras
```

**Check UVC gadget service:**
```bash
systemctl status setup-uvc-gadget.service
journalctl -u setup-uvc-gadget.service
```

### Build Failures

**Clean build directory:**
```bash
make clean
make -j$(nproc)
```

**Full clean (nuclear option):**
```bash
make distclean
make rpi0w2_uvc_defconfig
make -j$(nproc)
```

## Next Steps

### Enable Network Access

To enable WiFi and SSH access:

1. Edit `board/raspberrypi0w2-uvc/post-build.sh` to configure WiFi:
```bash
# Add WiFi configuration
cat > ${TARGET_DIR}/etc/wpa_supplicant.conf << EOF
network={
    ssid="YourWiFiSSID"
    psk="YourPassword"
}
EOF
```

2. Rebuild and reflash

### Customize Video Settings

Edit `/usr/local/bin/setup-uvc-gadget.sh` on the Pi to change:
- Resolution
- Frame rate
- Compression format

### Remote Access

**SSH into the Pi:**
```bash
ssh root@<pi-ip-address>
# No password by default - set one for security!
```

**Set root password:**
```bash
# On the Pi
passwd
```

## Support

If you encounter issues:
1. Check the main README.md for detailed documentation
2. Review kernel and system logs
3. Verify hardware connections
4. Test camera module separately

## Performance Tips

- Use 720p or lower for best performance
- MJPEG compression is less CPU-intensive than raw formats
- Consider reducing frame rate for smoother video
- Ensure adequate USB power delivery

Happy building! 🎥
