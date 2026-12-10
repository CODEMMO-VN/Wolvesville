#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, F002OutToHomeStatus) {
    F002OutToHomeStatusEnabled = 0,
    F002OutToHomeStatusProcessing = 1,
    F002OutToHomeStatusSuccess = 2,
    F002OutToHomeStatusFailed = 3
};

typedef NS_ENUM(NSInteger, F002OutToHomeState) {
    F002StateIdle = 0,
    F002StateDisconnectRequested = 1,
    F002StateDisconnectConfirmed = 2,
    F002StateTransitioningHome = 3,
    F002StateHomeReady = 4,
    F002StateFailed = 5
};

@interface F002MatchSnapshot : NSObject

@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, assign) BOOL homeReady;
@property (nonatomic, assign) NSInteger gameStage;
@property (nonatomic, assign) NSInteger realtimeConnectionState;
@property (nonatomic, assign) BOOL isQuitting;
@property (nonatomic, assign) BOOL localPlayerDead;
@property (nonatomic, assign) NSInteger localSeatIndex;
@property (nonatomic, copy) NSString *matchId;
@property (nonatomic, assign) BOOL voluntaryLeaveEventSent;
@property (nonatomic, assign) BOOL disconnectTriggered;
@property (nonatomic, copy) NSString *diagnosticDetail;

@end

@interface F002OutToHomeModels : NSObject

+ (NSString *)labelForStatus:(F002OutToHomeStatus)status;
+ (NSString *)labelForState:(F002OutToHomeState)state;
+ (NSString *)labelForConnectionState:(NSInteger)connectionState;
+ (NSArray<NSString *> *)allDiagnosticEventCodes;

@end

NS_ASSUME_NONNULL_END
