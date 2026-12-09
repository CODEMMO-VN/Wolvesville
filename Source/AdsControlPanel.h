#import <UIKit/UIKit.h>
#import "AdsEntitlementService.h"

@class AdsStatusPresenter;
@class AdsControlSettings;
@class AdsDiagnosticLogger;
@class MiscManager;
@class MultiChannelChatManager;
@class F002OutToHomeManager;
@class AnonymousIdentityManager;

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

- (instancetype)initWithContainerBounds:(CGRect)bounds
                                opacity:(CGFloat)opacity
                            miscManager:(MiscManager *)miscManager
                            chatManager:(MultiChannelChatManager *)chatManager
                       outToHomeManager:(F002OutToHomeManager *)outToHomeManager
               anonymousIdentityManager:(AnonymousIdentityManager *)anonymousIdentityManager;
- (void)applyTheme;
- (void)showAnimatedNearPoint:(CGPoint)anchorPoint inContainer:(UIView *)container;
- (void)dismissAnimatedWithCompletion:(nullable void (^)(void))completion;
- (void)reclampToSafeArea;
- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
                   settings:(AdsControlSettings *)settings
                     logger:(AdsDiagnosticLogger *)logger
                  runtimeOk:(BOOL)runtimeOk;

@end

NS_ASSUME_NONNULL_END
