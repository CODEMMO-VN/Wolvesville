TARGET := iphone:clang:latest:14.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AdsControl
AdsControl_FILES = Source/AdsOverlayTheme.m Source/AdsFloatingPositionStore.m Source/AdsFloatingDragHandler.m Source/AdsFloatingLauncher.m Source/AdsEntitlementService.m Source/AdsStatusPresenter.m Source/AdsDiagnosticLogger.m Source/ToolkitDiagnosticEvent.m Source/ToolkitDebugLogger.m Source/ToolkitDebugManager.m Source/ToolkitDebugExporter.m Source/ToolkitDebugSectionView.m Source/Il2CppRuntimeBridge.m Source/HiddenRolesModels.m Source/HiddenRolesLogger.m Source/RoleDataValidator.m Source/PlayerRoleRepository.m Source/MatchStateTracker.m Source/TestDataProvider.m Source/HiddenRolesPresenter.m Source/PlayerCardRoleRenderer.m Source/ShowAllPlayerRolesController.m Source/HiddenRolesManager.m Source/HiddenRolesSectionView.m Source/MiscModels.m Source/MiscSettings.m Source/MiscThrowItemController.m Source/MiscManager.m Source/MiscSectionView.m Source/MultiChannelChatModels.m Source/MultiChannelChatRepository.m Source/MultiChannelChatManager.m Source/MultiChannelChatSectionView.m Source/AdsControlPanel.m Source/AdsControlLifecycle.m Source/AdsControlEntry.mm
AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network
AdsControl_CFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wno-unused-parameter

include $(THEOS_MAKE_PATH)/tweak.mk
