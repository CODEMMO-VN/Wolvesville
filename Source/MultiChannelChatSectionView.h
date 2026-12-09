#import <UIKit/UIKit.h>

@class MultiChannelChatManager;

NS_ASSUME_NONNULL_BEGIN

@interface MultiChannelChatSectionView : UIView

- (instancetype)initWithFrame:(CGRect)frame manager:(MultiChannelChatManager *)manager;
- (void)applyTheme;
- (void)render;

@end

NS_ASSUME_NONNULL_END
