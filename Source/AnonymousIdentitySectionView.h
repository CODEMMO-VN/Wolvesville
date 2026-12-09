#import <UIKit/UIKit.h>

@class AnonymousIdentityManager;

NS_ASSUME_NONNULL_BEGIN

@interface AnonymousIdentitySectionView : UIView

- (instancetype)initWithFrame:(CGRect)frame manager:(AnonymousIdentityManager *)manager;
- (void)applyTheme;
- (void)render;

@end

NS_ASSUME_NONNULL_END
