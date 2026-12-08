#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, HiddenRolesSourceState) {
    HiddenRolesSourceUnknown = 0,
    HiddenRolesSourceChecking,
    HiddenRolesSourceUnavailable,
    HiddenRolesSourceAuthorizedTestFeed
};

@interface HiddenRolesTestService : NSObject

@property (nonatomic, assign, readonly) HiddenRolesSourceState sourceState;
@property (nonatomic, assign, readonly) BOOL isRefreshing;
@property (nonatomic, copy, readonly) NSString *sessionStatus;
@property (nonatomic, copy, readonly) NSString *dataSourceStatus;
@property (nonatomic, copy, readonly) NSString *playerListSummary;
@property (nonatomic, copy, readonly) NSString *roleInfoSummary;

- (void)refreshWithCompletion:(nullable void (^)(void))completion;

@end

NS_ASSUME_NONNULL_END
