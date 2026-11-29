export TARGET = iphone:clang:15.6:14.0
export ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = roothide
INSTALL_TARGET_PROCESSES = Preferences
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = Lynx2RespringFix
Lynx2RespringFix_FILES = Tweak.xm
Lynx2RespringFix_CFLAGS = -fobjc-arc
Lynx2RespringFix_LIBRARIES = roothide
include $(THEOS_MAKE_PATH)/tweak.mk
