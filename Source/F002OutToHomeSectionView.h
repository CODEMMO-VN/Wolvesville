#import <UIKit/UIKit.h>

@class F002OutToHomeManager;

NS_ASSUME_NONNULL_BEGIN

@interface F002OutToHomeSectionView : UIView

- (instancetype)initWithFrame:(CGRect)frame manager:(F002OutToHomeManager *)manager;
- (void)applyTheme;
- (void)render;

@end

NS_ASSUME_NONNULL_END
