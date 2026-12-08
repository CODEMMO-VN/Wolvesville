#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"
#import "MatchStateTracker.h"
#import "TestDataProvider.h"

NS_ASSUME_NONNULL_BEGIN

@interface HiddenRolesDashboardViewModel : NSObject

@property (nonatomic, copy) NSString *sessionStatusText;
@property (nonatomic, copy) NSString *matchIdText;
@property (nonatomic, copy) NSString *matchStateText;
@property (nonatomic, copy) NSString *dataSourceStatusText;
@property (nonatomic, copy) NSString *playerCountText;
@property (nonatomic, copy) NSString *verifiedCountText;
@property (nonatomic, copy) NSString *unknownCountText;
@property (nonatomic, copy) NSString *lastUpdatedText;
@property (nonatomic, copy) NSString *diagnosticsSummaryText;

@end

@interface HiddenRolesPresenter : NSObject

- (HiddenRolesDashboardViewModel *)buildDashboardWithMatchTracker:(MatchStateTracker *)tracker
                                                         provider:(TestDataProvider *)provider
                                                          records:(NSArray<HiddenRolePlayerRecord *> *)records
                                                      lastUpdated:(nullable NSDate *)lastUpdated;
- (NSString *)formatRowTitleForRecord:(HiddenRolePlayerRecord *)record;
- (NSString *)formatRowSubtitleForRecord:(HiddenRolePlayerRecord *)record;
- (NSString *)formatDetailTextForRecord:(nullable HiddenRolePlayerRecord *)record;
- (NSString *)exportReportTextWithDashboard:(HiddenRolesDashboardViewModel *)dashboard
                                    records:(NSArray<HiddenRolePlayerRecord *> *)records;

@end

NS_ASSUME_NONNULL_END
