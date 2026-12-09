TARGET := iphone:clang:latest:14.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AdsControl
AdsControl_FILES = Source/AdsOverlayTheme.m Source/AdsFloatingPositionStore.m Source/AdsFloatingDragHandler.m Source/AdsFloatingLauncher.m Source/AdsEntitlementService.m Source/AdsStatusPresenter.m Source/AdsDiagnosticLogger.m Source/ToolkitDiagnosticEvent.m Source/ToolkitDebugLogger.m Source/ToolkitDebugManager.m Source/ToolkitDebugExporter.m Source/Il2CppRuntimeBridge.m Source/MiscModels.m Source/MiscSettings.m Source/MiscThrowItemController.m Source/MiscManager.m Source/MiscSectionView.m Source/MultiChannelChatModels.m Source/MultiChannelChatRepository.m Source/MultiChannelChatManager.m Source/MultiChannelChatSectionView.m Source/F002OutToHomeModels.m Source/F002OutToHomeManager.m Source/F002OutToHomeSectionView.m Source/AnonymousIdentityModels.m Source/AnonymousIdentityManager.m Source/AnonymousIdentitySectionView.m Source/AdsControlPanel.m Source/AdsControlLifecycle.m Source/AdsControlEntry.mm
AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network
AdsControl_CFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wno-unused-parameter

include $(THEOS_MAKE_PATH)/tweak.mk
