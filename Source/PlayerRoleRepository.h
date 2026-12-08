#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface PlayerRoleRepository : NSObject

@property (nonatomic, copy, readonly) NSString *activeMatchId;

- (void)beginMatchSession:(NSString *)matchId;
- (void)upsertRecords:(NSArray<HiddenRolePlayerRecord *> *)records;
- (void)replaceRecords:(NSArray<HiddenRolePlayerRecord *> *)records forMatchId:(NSString *)matchId;
- (NSArray<HiddenRolePlayerRecord *> *)allRecords;
- (NSArray<HiddenRolePlayerRecord *> *)filteredRecordsWithQuery:(nullable NSString *)query;
- (void)clearAll;

@end

NS_ASSUME_NONNULL_END
