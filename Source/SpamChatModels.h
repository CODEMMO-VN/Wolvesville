#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, SpamChatStatus) {
    SpamChatStatusIdle = 0,
    SpamChatStatusRunning,
    SpamChatStatusCompleted,
    SpamChatStatusStopped,
    SpamChatStatusRejected
};

typedef NS_ENUM(NSInteger, SpamChatDeliveryStage) {
    SpamChatDeliveryStageNone = 0,
    SpamChatDeliveryStageClientCreated,
    SpamChatDeliveryStageDispatched,
    SpamChatDeliveryStageServerConfirmed
};

FOUNDATION_EXPORT NSInteger const kSpamChatMinRepeatCount;
FOUNDATION_EXPORT NSInteger const kSpamChatMaxRepeatCount;
FOUNDATION_EXPORT NSTimeInterval const kSpamChatMinIntervalSec;
FOUNDATION_EXPORT NSTimeInterval const kSpamChatMaxIntervalSec;

@interface SpamChatRuntimeSnapshot : NSObject

@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, assign) BOOL realtimeConnected;
@property (nonatomic, assign) BOOL controllerAlive;
@property (nonatomic, assign) NSInteger localSeatIndex;
@property (nonatomic, assign) NSInteger gameStage;
@property (nonatomic, assign) NSUInteger matchingMessageCount;
@property (nonatomic, assign) uintptr_t controllerPointer;
@property (nonatomic, copy) NSString *reason;

@end

NSString *SpamChatStatusLabel(SpamChatStatus status);
NSString *SpamChatDeliveryStageLabel(SpamChatDeliveryStage stage);

NS_ASSUME_NONNULL_END
