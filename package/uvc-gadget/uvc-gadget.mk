################################################################################
#
# uvc-gadget
#
################################################################################

UVC_GADGET_VERSION = master
UVC_GADGET_SITE = $(call github,kbingham,uvc-gadget,$(UVC_GADGET_VERSION))
UVC_GADGET_LICENSE = GPL-2.0+
UVC_GADGET_LICENSE_FILES = COPYING

UVC_GADGET_DEPENDENCIES = host-pkgconf

$(eval $(meson-package))
