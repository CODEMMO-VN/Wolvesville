#import <Foundation/Foundation.h>
#import "MiscModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscThrowItemController : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, assign, readonly) MiscFeatureStatus status;
@property (nonatomic, assign, readonly) ThrowItemDiagnosticCode lastDiagnosticCode;
@property (nonatomic, assign, readonly) ThrowItemSendStage lastSendStage;
@property (nonatomic, copy, readonly) NSString *detail;
@property (nonatomic, copy, readonly) NSString *activeItemId;
@property (nonatomic, assign, readonly) NSTimeInterval intervalSeconds;
@property (nonatomic, copy, nullable) void (^onStateUpdated)(void);

- (void)applyEnabled:(BOOL)enabled targetSeatIdx:(NSInteger)seatIdxTo;
- (void)applyEnabled:(BOOL)enabled
       targetSeatIdx:(NSInteger)seatIdxTo
      selectedItemId:(nullable NSString *)itemId
     intervalSeconds:(NSTimeInterval)intervalSeconds;
- (void)updateIntervalSeconds:(NSTimeInterval)intervalSeconds;
- (void)updateSelectedItemId:(nullable NSString *)itemId;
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
