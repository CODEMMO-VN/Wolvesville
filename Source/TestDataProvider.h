#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"
#import "HiddenRolesLogger.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, TestDataProviderStatus) {
    TestDataProviderStatusUnavailable = 0,
    TestDataProviderStatusAuthorized,
    TestDataProviderStatusUnauthorized,
    TestDataProviderStatusError
};

@interface TestDataProvider : NSObject

@property (nonatomic, assign, readonly) TestDataProviderStatus status;
@property (nonatomic, copy, readonly) NSString *sourceName;
@property (nonatomic, copy, readonly, nullable) NSString *lastErrorMessage;
@property (nonatomic, copy, nullable) NSString *authorizedFeedURLString;

- (instancetype)initWithLogger:(HiddenRolesLogger *)logger;
- (NSString *)statusLabel;
- (void)fetchAuthorizedTestSnapshotWithCompletion:(void (^)(NSString * _Nullable matchId, HiddenRoleMatchState state, NSArray<HiddenRolePlayerRecord *> * _Nullable records, NSError * _Nullable error))completion;
- (nullable NSArray<HiddenRolePlayerRecord *> *)parseAuthorizedSnapshotDictionary:(NSDictionary *)json
                                                                      outMatchId:(NSString * _Nullable * _Nullable)outMatchId
                                                                        outState:(HiddenRoleMatchState *)outState;

@end

NS_ASSUME_NONNULL_END
