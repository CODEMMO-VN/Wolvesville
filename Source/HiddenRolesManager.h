#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"
#import "HiddenRolesLogger.h"
#import "MatchStateTracker.h"
#import "TestDataProvider.h"
#import "RoleDataValidator.h"
#import "PlayerRoleRepository.h"
#import "HiddenRolesPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@interface HiddenRolesManager : NSObject

@property (nonatomic, strong, readonly) MatchStateTracker *matchTracker;
@property (nonatomic, strong, readonly) TestDataProvider *dataProvider;
@property (nonatomic, strong, readonly) RoleDataValidator *validator;
@property (nonatomic, strong, readonly) PlayerRoleRepository *repository;
@property (nonatomic, strong, readonly) HiddenRolesPresenter *presenter;
@property (nonatomic, strong, readonly) HiddenRolesLogger *logger;

@property (nonatomic, copy, nullable) void (^onMatchEnded)(void);
@property (nonatomic, assign) BOOL showAllPlayerRoles;
@property (nonatomic, copy, nullable) NSString *selectedPlayerId;
@property (nonatomic, copy, nullable) NSString *searchQuery;
@property (nonatomic, strong, readonly, nullable) NSDate *lastUpdated;

+ (instancetype)sharedManager;
- (void)refreshTestDataWithCompletion:(nullable void (^)(void))completion;
- (void)clearTestSession;
- (HiddenRolesDashboardViewModel *)currentDashboard;
- (NSArray<HiddenRolePlayerRecord *> *)visibleRecords;
- (nullable HiddenRolePlayerRecord *)selectedRecord;
- (NSString *)exportReport;

@end

NS_ASSUME_NONNULL_END
