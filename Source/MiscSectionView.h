#import <UIKit/UIKit.h>

@class MiscManager;

NS_ASSUME_NONNULL_BEGIN

@interface MiscSectionView : UIView

- (instancetype)initWithFrame:(CGRect)frame manager:(MiscManager *)manager;
- (void)applyTheme;
- (void)render;

@end

NS_ASSUME_NONNULL_END
