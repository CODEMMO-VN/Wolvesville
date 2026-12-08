#import <UIKit/UIKit.h>

@class HiddenRolesManager;

NS_ASSUME_NONNULL_BEGIN

@interface HiddenRolesSectionView : UIView

@property (nonatomic, copy, nullable) void (^onShowAllToggled)(BOOL enabled);
@property (nonatomic, copy, nullable) void (^onSessionCleared)(void);

- (instancetype)initWithFrame:(CGRect)frame manager:(HiddenRolesManager *)manager;
- (void)applyTheme;
- (void)render;
- (void)refreshIfEnabled;
- (BOOL)containsTableView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
