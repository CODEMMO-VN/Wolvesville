#import <UIKit/UIKit.h>
#import "AdsEntitlementService.h"

@class AdsStatusPresenter;
@class AdsControlSettings;
@class AdsDiagnosticLogger;
@class HiddenRolesTestService;

NS_ASSUME_NONNULL_BEGIN

@interface AdsControlPanel : UIView

@property (nonatomic, copy, nullable) void (^onCloseTapped)(void);
@property (nonatomic, copy, nullable) void (^onMinimizeTapped)(void);
@property (nonatomic, copy, nullable) void (^onRefreshTapped)(void);
@property (nonatomic, copy, nullable) void (^onOpenPurchaseTapped)(void);
@property (nonatomic, copy, nullable) void (^onLauncherToggleChanged)(BOOL visible);
@property (nonatomic, copy, nullable) void (^onLauncherSizeChanged)(CGFloat sizePt);
@property (nonatomic, copy, nullable) void (^onMenuOpacityChanged)(CGFloat opacity);
@property (nonatomic, copy, nullable) void (^onResetSettingsTapped)(void);
@property (nonatomic, copy, nullable) void (^onClearLogsTapped)(void);
@property (nonatomic, copy, nullable) void (^onTestRefreshTapped)(void);

- (instancetype)initWithContainerBounds:(CGRect)bounds opacity:(CGFloat)opacity;
- (void)showAnimatedNearPoint:(CGPoint)anchorPoint inContainer:(UIView *)container;
- (void)dismissAnimatedWithCompletion:(nullable void (^)(void))completion;
- (void)reclampToSafeArea;
- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
                   settings:(AdsControlSettings *)settings
                     logger:(AdsDiagnosticLogger *)logger
                testService:(HiddenRolesTestService *)testService
                  runtimeOk:(BOOL)runtimeOk;

@end

NS_ASSUME_NONNULL_END
