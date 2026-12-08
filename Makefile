TARGET := iphone:clang:latest:14.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AdsControl
AdsControl_FILES = \
	Source/AdsOverlayTheme.m \
	Source/AdsFloatingPositionStore.m \
	Source/AdsFloatingDragHandler.m \
	Source/AdsFloatingLauncher.m \
	Source/AdsEntitlementService.m \
	Source/AdsStatusPresenter.m \
	Source/AdsControlPanel.m \
	Source/AdsControlLifecycle.m \
	Source/AdsControlEntry.mm

AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network
AdsControl_CFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wextra
AdsControl_CCFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wextra

include $(THEOS_MAKE_PATH)/tweak.mk
