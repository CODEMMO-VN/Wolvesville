#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface PlayerCardRoleRenderer : NSObject

@property (nonatomic, assign, readonly) NSUInteger activeCardCount;
@property (nonatomic, copy, readonly) NSString *lastRenderSummary;

+ (int32_t)roleCodeForRoleIdentifier:(nullable NSString *)roleNameOrId;

- (void)renderIndicatorsForMatchId:(nullable NSString *)matchId
                        matchState:(HiddenRoleMatchState)matchState
                           records:(NSArray<HiddenRolePlayerRecord *> *)records;

- (void)restoreOriginalCardIndicators;

@end

NS_ASSUME_NONNULL_END
