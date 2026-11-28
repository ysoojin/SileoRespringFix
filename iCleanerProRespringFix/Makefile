# iCleaner Pro-only respring shim, built natively for RootHide.
export TARGET = iphone:clang:15.6:14.0
export ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = roothide

INSTALL_TARGET_PROCESSES = iCleaner

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = iCleanerProRespringFix
iCleanerProRespringFix_FILES = Tweak.xm
iCleanerProRespringFix_CFLAGS = -fobjc-arc
iCleanerProRespringFix_LIBRARIES = roothide

include $(THEOS_MAKE_PATH)/tweak.mk
