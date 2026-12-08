#import <UIKit/UIKit.h>
#import "AdsEntitlementService.h"

@class AdsStatusPresenter;

NS_ASSUME_NONNULL_BEGIN

@interface AdsControlPanel : UIView

@property (nonatomic, copy, nullable) void (^onCloseTapped)(void);
@property (nonatomic, copy, nullable) void (^onMinimizeTapped)(void);
@property (nonatomic, copy, nullable) void (^onRefreshTapped)(void);
@property (nonatomic, copy, nullable) void (^onOpenPurchaseTapped)(void);

- (instancetype)initWithContainerBounds:(CGRect)bounds;
- (void)showAnimatedNearPoint:(CGPoint)anchorPoint inContainer:(UIView *)container;
- (void)dismissAnimatedWithCompletion:(nullable void (^)(void))completion;
- (void)reclampToSafeArea;
- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement;

@end

NS_ASSUME_NONNULL_END
