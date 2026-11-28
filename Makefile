# SileoRespringFix: build a native RootHide package with RootHide Theos.
# The original project needs this because its Logos hook references a Swift class.
GO_EASY_ON_ME = 1

export TARGET = iphone:clang:latest:14.0
export ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME ?= roothide

INSTALL_TARGET_PROCESSES = Sileo

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SileoRespringFix
SileoRespringFix_FILES = Tweak.xm
SileoRespringFix_CFLAGS = -fobjc-arc
SileoRespringFix_LIBRARIES = roothide

include $(THEOS_MAKE_PATH)/tweak.mk
