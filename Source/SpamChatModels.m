#import "SpamChatModels.h"

NSInteger const kSpamChatMinRepeatCount = 1;
NSInteger const kSpamChatMaxRepeatCount = 20;
NSTimeInterval const kSpamChatMinIntervalSec = 1.0;
NSTimeInterval const kSpamChatMaxIntervalSec = 30.0;

@implementation SpamChatRuntimeSnapshot

- (instancetype)init {
    self = [super init];
    if (self) {
        _localSeatIndex = -1;
        _reason = @"Not initialized";
    }
    return self;
}

@end

NSString *SpamChatStatusLabel(SpamChatStatus status) {
    switch (status) {
        case SpamChatStatusIdle: return @"Idle";
        case SpamChatStatusRunning: return @"Running";
        case SpamChatStatusCompleted: return @"Completed";
        case SpamChatStatusStopped: return @"Stopped";
        case SpamChatStatusRejected: return @"Rejected";
    }
    return @"Idle";
}

NSString *SpamChatDeliveryStageLabel(SpamChatDeliveryStage stage) {
    switch (stage) {
        case SpamChatDeliveryStageNone: return @"None";
        case SpamChatDeliveryStageClientCreated: return @"Created";
        case SpamChatDeliveryStageDispatched: return @"Dispatched";
        case SpamChatDeliveryStageServerConfirmed: return @"Confirmed";
    }
    return @"None";
}
