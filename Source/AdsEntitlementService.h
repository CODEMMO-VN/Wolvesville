#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AdsEntitlementState) {
    AdsEntitlementStateChecking = 0,
    AdsEntitlementStateActive,
    AdsEntitlementStateInactive,
    AdsEntitlementStateUnavailable
};

typedef NS_ENUM(NSInteger, AdsEntitlementErrorCode) {
    AdsEntitlementErrorNone = 0,
    AdsEntitlementErrorOffline,
    AdsEntitlementErrorTimeout,
    AdsEntitlementErrorUnsupportedOS,
    AdsEntitlementErrorNoServerBridge
};

typedef NS_ENUM(NSInteger, AdsTestScenario) {
    AdsTestScenarioLiveCheck = 0,
    AdsTestScenarioSimulatedAdLoad,
    AdsTestScenarioSimulatedAdFailure,
    AdsTestScenarioSimulatedAdCancelled,
    AdsTestScenarioSimulatedOffline
};

typedef NS_ENUM(NSInteger, AdsDiagnosticEventState) {
    AdsDiagEventRequested = 0,
    AdsDiagEventLoadStarted,
    AdsDiagEventLoaded,
    AdsDiagEventDisplayed,
    AdsDiagEventDismissed,
    AdsDiagEventFailed,
    AdsDiagEventSuppressedByTestMode,
    AdsDiagEventRewardCallbackReceived,
    AdsDiagEventServerRewardConfirmed
};

typedef NS_ENUM(NSInteger, AdsLifecycleState) {
    AdsLifecycleStateIdle = 0,
    AdsLifecycleStateRequesting,
    AdsLifecycleStateLoaded,
    AdsLifecycleStatePresenting,
    AdsLifecycleStateDisplayed,
    AdsLifecycleStateDismissed,
    AdsLifecycleStateFailed,
    AdsLifecycleStateNotAvailable
};

@interface AdsEntitlementService : NSObject

@property (nonatomic, assign) BOOL adsControlEnabled;
@property (nonatomic, assign, readonly) AdsEntitlementState currentState;
@property (nonatomic, assign, readonly) AdsEntitlementErrorCode lastErrorCode;
@property (nonatomic, assign, readonly) BOOL isChecking;
@property (nonatomic, assign, readonly) AdsDiagnosticEventState lastAdEventState;
@property (nonatomic, assign, readonly) AdsLifecycleState lifecycleState;
@property (nonatomic, copy, readonly) NSString *verificationDetail;
@property (nonatomic, copy, readonly) NSString *testStatusText;
@property (nonatomic, copy, readonly) NSString *errorReasonText;

+ (BOOL)isAdsControlSuppressionActive;
+ (NSString *)labelForAdEventState:(AdsDiagnosticEventState)state;
+ (NSString *)labelForLifecycleState:(AdsLifecycleState)state;
- (void)recordAdEventState:(AdsDiagnosticEventState)state detail:(nullable NSString *)detail;
- (void)verifyWithCompletion:(void (^)(AdsEntitlementState state, NSString *detail))completion;
- (void)runIsolatedTestScenario:(AdsTestScenario)scenario
                     completion:(nullable void (^)(AdsEntitlementState state, NSString *detail))completion;

@end

NS_ASSUME_NONNULL_END
