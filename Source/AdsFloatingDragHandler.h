#import <UIKit/UIKit.h>

@class AdsFloatingPositionStore;

NS_ASSUME_NONNULL_BEGIN

@interface AdsFloatingDragHandler : NSObject

@property (nonatomic, copy, nullable) void (^onTapped)(void);

- (instancetype)initWithTargetView:(UIView *)targetView
                     containerView:(UIView *)containerView
                             store:(AdsFloatingPositionStore *)store;
- (void)applyStoredPosition;
- (void)reclampToSafeArea;

@end

NS_ASSUME_NONNULL_END
