ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0
THEOS_PACKAGE_SCHEME = roothide
include $(THEOS)/makefiles/common.mk
BUNDLE_NAME = BPCheck
BPCheck_FILES = BPCheckController.m
BPCheck_FRAMEWORKS = UIKit Foundation
BPCheck_PRIVATE_FRAMEWORKS = Preferences
BPCheck_INSTALL_PATH = /Library/PreferenceBundles
BPCheck_CFLAGS = -fobjc-arc
include $(THEOS_MAKE_PATH)/bundle.mk
