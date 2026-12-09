#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface ShowAllPlayerRolesController : NSObject

@property (nonatomic, assign, readonly) NSUInteger activeCardIndicatorCount;
@property (nonatomic, copy, readonly) NSString *lastSyncSummary;

+ (instancetype)sharedController;
+ (int32_t)roleCodeForRoleIdentifier:(nullable NSString *)roleNameOrId;

- (void)applyWithEnabled:(BOOL)enabled
                 matchId:(nullable NSString *)matchId
              matchState:(HiddenRoleMatchState)matchState
                 records:(NSArray<HiddenRolePlayerRecord *> *)records;

- (void)clearAllCardIndicators;

@end

NS_ASSUME_NONNULL_END
