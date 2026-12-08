#import <UIKit/UIKit.h>
#import "AdsEntitlementService.h"

@class AdsStatusPresenter;
@class AdsControlSettings;
@class AdsDiagnosticLogger;
@class HiddenRolesManager;
@class MiscTestController;

NS_ASSUME_NONNULL_BEGIN

@interface AdsControlPanel : UIView

@property (nonatomic, copy, nullable) void (^onCloseTapped)(void);
@property (nonatomic, copy, nullable) void (^onMinimizeTapped)(void);
@property (nonatomic, copy, nullable) void (^onRefreshTapped)(void);
@property (nonatomic, copy, nullable) void (^onAdsControlToggleChanged)(BOOL enabled);
@property (nonatomic, copy, nullable) void (^onLauncherToggleChanged)(BOOL visible);
@property (nonatomic, copy, nullable) void (^onLauncherSizeChanged)(CGFloat sizePt);
@property (nonatomic, copy, nullable) void (^onMenuOpacityChanged)(CGFloat opacity);
@property (nonatomic, copy, nullable) void (^onThemeChanged)(BOOL isDark);
@property (nonatomic, copy, nullable) void (^onResetSettingsTapped)(void);
@property (nonatomic, copy, nullable) void (^onClearLogsTapped)(void);
@property (nonatomic, copy, nullable) void (^onShowAllRolesToggleChanged)(BOOL enabled);
@property (nonatomic, copy, nullable) void (^onTestRefreshTapped)(void);
@property (nonatomic, copy, nullable) void (^onTestClearTapped)(void);
@property (nonatomic, copy, nullable) void (^onTestExportTapped)(void);
@property (nonatomic, copy, nullable) void (^onTestSearchChanged)(NSString *query);
@property (nonatomic, copy, nullable) void (^onTestPlayerSelected)(NSString *playerId);
@property (nonatomic, copy, nullable) void (^onMiscVoiceDeadChanged)(BOOL enabled);
@property (nonatomic, copy, nullable) void (^onMiscVoiceMutedChanged)(BOOL enabled);
@property (nonatomic, copy, nullable) void (^onMiscIdxToChanged)(NSInteger idxTo);
@property (nonatomic, copy, nullable) void (^onMiscSpamThrowChanged)(BOOL enabled);

- (instancetype)initWithContainerBounds:(CGRect)bounds opacity:(CGFloat)opacity;
- (void)applyTheme;
- (void)showAnimatedNearPoint:(CGPoint)anchorPoint inContainer:(UIView *)container;
- (void)dismissAnimatedWithCompletion:(nullable void (^)(void))completion;
- (void)reclampToSafeArea;
- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
                   settings:(AdsControlSettings *)settings
                     logger:(AdsDiagnosticLogger *)logger
         hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
             miscController:(MiscTestController *)miscController
                  runtimeOk:(BOOL)runtimeOk;

@end

NS_ASSUME_NONNULL_END
