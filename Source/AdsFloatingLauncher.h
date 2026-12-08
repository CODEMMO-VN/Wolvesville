#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdsFloatingLauncher : UIView

- (instancetype)initWithFrame:(CGRect)frame;
- (void)applyLauncherSize:(CGFloat)sizePt;
- (void)setCompactDimmed:(BOOL)dimmed;

@end

NS_ASSUME_NONNULL_END
