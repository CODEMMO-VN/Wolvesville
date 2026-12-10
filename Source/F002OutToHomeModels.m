#import "F002OutToHomeModels.h"

@implementation F002MatchSnapshot

- (instancetype)init {
    self = [super init];
    if (self) {
        _matchId = @"Unknown";
        _localSeatIndex = -1;
        _diagnosticDetail = @"Idle";
    }
    return self;
}

@end

@implementation F002OutToHomeModels

+ (NSString *)labelForStatus:(F002OutToHomeStatus)status {
    switch (status) {
        case F002OutToHomeStatusEnabled: return @"Enabled";
        case F002OutToHomeStatusProcessing: return @"Processing";
        case F002OutToHomeStatusSuccess: return @"Success (Client Dispatched)";
        case F002OutToHomeStatusFailed: return @"Failed";
    }
}

+ (NSString *)labelForState:(F002OutToHomeState)state {
    switch (state) {
        case F002StateIdle: return @"IDLE";
        case F002StateDisconnectRequested: return @"DISCONNECT_REQUESTED";
        case F002StateDisconnectConfirmed: return @"DISCONNECT_CONFIRMED";
        case F002StateTransitioningHome: return @"TRANSITIONING_HOME";
        case F002StateHomeReady: return @"HOME_READY";
        case F002StateFailed: return @"FAILED";
        default: return @"IDLE";
    }
}

+ (NSString *)labelForConnectionState:(NSInteger)connectionState {
    switch (connectionState) {
        case 0: return @"InitSetup";
        case 1: return @"ConnectIntentBegin";
        case 2: return @"ConnectIntentCompleted";
        case 3: return @"Reconnecting";
        case 4: return @"Reconnected";
        case 5: return @"DisconnectIntentBegin";
        case 6: return @"DisconnectIntentCompleted";
        case 7: return @"ConnectionError";
        default: return [NSString stringWithFormat:@"Unknown(%ld)", (long)connectionState];
    }
}

+ (NSArray<NSString *> *)allDiagnosticEventCodes {
    return @[
        @"OUT_HOME_CLICKED",
        @"MATCH_STATE_CAPTURED",
        @"VOLUNTARY_LEAVE_EVENT_OBSERVED",
        @"DISCONNECT_REQUEST_OBSERVED",
        @"CONNECTION_CLOSING",
        @"CONNECTION_CLOSED",
        @"HEARTBEAT_STATE_CHANGED",
        @"RECONNECT_EVENT",
        @"SESSION_RESTORED",
        @"HOME_TRANSITION_COMPLETED",
        @"BACKEND_FLEE_STATUS_RECEIVED",
        @"RANK_RESULT_RECEIVED",
        @"REPUTATION_RESULT_RECEIVED",
        @"PUNISHMENT_MAIL_RECEIVED",
        @"OUT_HOME_ERROR"
    ];
}

@end
