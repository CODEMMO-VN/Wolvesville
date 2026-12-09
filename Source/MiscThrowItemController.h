#import <Foundation/Foundation.h>
#import "MiscModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscThrowItemController : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, assign, readonly) MiscFeatureStatus status;
@property (nonatomic, assign, readonly) ThrowItemDiagnosticCode lastDiagnosticCode;
@property (nonatomic, copy, readonly) NSString *detail;

- (void)applyEnabled:(BOOL)enabled targetSeatIdx:(NSInteger)seatIdxTo;
- (void)stopForReason:(NSString *)reason;
- (ThrowItemDiagnosticCode)runDiagnosticWithTargetSeat:(NSInteger)seatIdxTo executeAuthorizedThrow:(BOOL)execute;
- (MiscFeatureStatus)evaluateThrowSequenceWithOwned:(BOOL)owned
                                           quantity:(NSInteger)quantity
                                    cooldownSeconds:(NSTimeInterval)cooldown
                                      targetSeatIdx:(NSInteger)seatIdxTo
                                        matchActive:(BOOL)matchActive
                                      networkOnline:(BOOL)online
                                     requestedCount:(NSInteger)count;

@end

NS_ASSUME_NONNULL_END
