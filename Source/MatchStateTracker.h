#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MatchStateTracker : NSObject

@property (nonatomic, copy, readonly, nullable) NSString *currentMatchId;
@property (nonatomic, assign, readonly) HiddenRoleMatchState currentState;
@property (nonatomic, assign, readonly) BOOL isSessionActive;
@property (nonatomic, strong, readonly, nullable) NSDate *sessionStartedAt;

- (BOOL)updateMatchId:(nullable NSString *)matchId state:(HiddenRoleMatchState)state;
- (void)resetSession;
- (NSString *)stateLabel;

@end

NS_ASSUME_NONNULL_END
