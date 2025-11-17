# Notes for updating the Buildroot configuration

## Before building, you MUST:

1. **Add the UVC gadget package to Buildroot's package menu:**
   
   Edit `package/Config.in` in your Buildroot directory and add:
   ```
   source "package/uvc-gadget/Config.in"
   ```
   (Add it in the "Hardware handling" section for organization)

2. **Update the defconfig to include post-build and post-image scripts:**
   
   The following lines should be added to `configs/rpi0w2_uvc_defconfig`:
   ```
   BR2_ROOTFS_OVERLAY="board/raspberrypi0w2-uvc/rootfs-overlay"
   BR2_ROOTFS_POST_BUILD_SCRIPT="board/raspberrypi0w2-uvc/post-build.sh"
   BR2_ROOTFS_POST_IMAGE_SCRIPT="board/raspberrypi0w2-uvc/post-image.sh"
   BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES="board/raspberrypi0w2-uvc/linux-uvc.config"
   ```

3. **Install genimage:**
   
   The post-image script requires genimage:
   ```bash
   # Ubuntu/Debian
   sudo apt-get install genimage
   
   # Or Buildroot will build host-genimage automatically
   ```

## File Permissions

Ensure these scripts are executable:
- `board/raspberrypi0w2-uvc/post-build.sh`
- `board/raspberrypi0w2-uvc/post-image.sh`
- `board/raspberrypi0w2-uvc/rootfs-overlay/usr/local/bin/setup-uvc-gadget.sh`

## Testing the Configuration

Before full build, validate the configuration:
```bash
make rpi0w2_uvc_defconfig
make menuconfig  # Review settings
make savedefconfig  # Save any changes
```

## Common Issues

1. **Missing host tools:** Buildroot will download and build them
2. **Kernel config fragment not applied:** Check BR2_LINUX_KERNEL_CONFIG_FRAGMENT_FILES
3. **Overlay not included:** Verify BR2_ROOTFS_OVERLAY path is correct
