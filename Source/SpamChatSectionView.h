#import <UIKit/UIKit.h>

@class SpamChatManager;

NS_ASSUME_NONNULL_BEGIN

@interface SpamChatSectionView : UIView

- (instancetype)initWithFrame:(CGRect)frame manager:(SpamChatManager *)manager;
- (void)applyTheme;
- (void)render;

@end

NS_ASSUME_NONNULL_END
