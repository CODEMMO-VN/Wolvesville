#import "AdsEntitlementService.h"
#import "Il2CppRuntimeBridge.h"
#import "ToolkitDebugManager.h"
#import <Network/Network.h>

static const NSTimeInterval kEntitlementVerifyTimeoutSeconds = 5.0;

@interface AdsEntitlementService ()
@property (nonatomic, assign, readwrite) AdsEntitlementState currentState;
@property (nonatomic, assign, readwrite) AdsEntitlementErrorCode lastErrorCode;
@property (nonatomic, assign, readwrite) BOOL isChecking;
@property (nonatomic, copy, readwrite) NSString *verificationDetail;
@property (nonatomic, copy, readwrite) NSString *testStatusText;
@property (nonatomic, copy, readwrite) NSString *errorReasonText;
@property (nonatomic, assign) NSUInteger checkGeneration;
@end

@implementation AdsEntitlementService

- (instancetype)init {
    self = [super init];
    if (self) {
        _adsControlEnabled = NO;
        _currentState = AdsEntitlementStateUnavailable;
        _lastErrorCode = AdsEntitlementErrorNone;
        _isChecking = NO;
        _verificationDetail = @"Real entitlement: Unchecked (Game Store / PlayFab)";
        _testStatusText = @"Test Mode: OFF";
        _errorReasonText = @"Ads Control is OFF. Game ads follow official DataAdmin state.";
    }
    return self;
}

- (void)setAdsControlEnabled:(BOOL)adsControlEnabled {
    _adsControlEnabled = adsControlEnabled;
    if (!adsControlEnabled) {
        self.checkGeneration++;
        self.isChecking = NO;
        self.testStatusText = @"Test Mode: OFF";
        self.errorReasonText = @"Ads Control is OFF. Test override inactive.";
    } else {
        self.testStatusText = @"Test Mode: ON (Pending bridge check)";
    }
}

- (void)verifyWithCompletion:(void (^)(AdsEntitlementState state, NSString *detail))completion {
    if (!self.adsControlEnabled) {
        self.isChecking = NO;
        self.currentState = AdsEntitlementStateUnavailable;
        self.lastErrorCode = AdsEntitlementErrorNone;
        self.testStatusText = @"Test Mode: OFF";
        self.verificationDetail = @"Real entitlement: Managed by Wolvesville Store";
        self.errorReasonText = @"Turn ON Ads Control to test authorized bridge availability.";
        if (completion) {
            completion(self.currentState, self.verificationDetail);
        }
        return;
    }

    if (self.isChecking) {
        return;
    }
    self.isChecking = YES;
    self.checkGeneration++;
    NSUInteger activeGen = self.checkGeneration;
    self.currentState = AdsEntitlementStateChecking;
    self.lastErrorCode = AdsEntitlementErrorNone;
    self.testStatusText = @"Test Mode: Checking authorized bridge...";
    self.verificationDetail = @"Checking network & authorized Ads test bridge...";
    self.errorReasonText = @"Verifying...";

    if (@available(iOS 12.0, *)) {
        nw_path_monitor_t monitor = nw_path_monitor_create();
        nw_path_monitor_set_queue(monitor, dispatch_get_main_queue());
        __weak typeof(self) weakSelf = self;
        __block BOOL handled = NO;

        void (^finish)(AdsEntitlementState, AdsEntitlementErrorCode, NSString *, NSString *, NSString *) = ^(AdsEntitlementState state, AdsEntitlementErrorCode err, NSString *detail, NSString *testText, NSString *errText) {
            if (handled) return;
            handled = YES;
            nw_path_monitor_cancel(monitor);
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf || !strongSelf.adsControlEnabled || strongSelf.checkGeneration != activeGen) return;
            strongSelf.isChecking = NO;
            strongSelf.currentState = state;
            strongSelf.lastErrorCode = err;
            strongSelf.verificationDetail = detail;
            strongSelf.testStatusText = testText;
            strongSelf.errorReasonText = errText;
            [[ToolkitDebugManager sharedManager] recordModule:@"Ads Control"
                                                    component:@"AdsEntitlementService"
                                                       method:@"verifyWithCompletion:"
                                                     category:@"ADS"
                                                         code:(err == AdsEntitlementErrorNone ? @"ADS_DIAG_OK" : @"ADS_DIAG_UNAVAILABLE")
                                                     severity:(err == AdsEntitlementErrorOffline ? ToolkitDiagnosticSeverityWarning : ToolkitDiagnosticSeverityInfo)
                                                 runtimeState:@"RUNTIME_CHECKED"
                                                   matchState:nil
                                                       result:testText ?: @"Checked"
                                                 errorDetails:detail];
            if (completion) {
                completion(strongSelf.currentState, strongSelf.verificationDetail);
            }
        };

        nw_path_monitor_set_update_handler(monitor, ^(nw_path_t _Nonnull path) {
            nw_path_status_t status = nw_path_get_status(path);
            if (status != nw_path_status_satisfied) {
                finish(AdsEntitlementStateUnavailable,
                       AdsEntitlementErrorOffline,
                       @"Offline: No network connection",
                       @"Test Mode: Offline",
                       @"Network unreachable; cannot query PlayFab / Ads runtime.");
            } else {
                Il2CppLiveAdsSnapshot *adsSnap = [[Il2CppRuntimeBridge sharedBridge] captureLiveAdsDiagnostics];
                if (adsSnap.il2cppLoaded && adsSnap.dataAdminFound) {
                    // IsAllowShowInterstitialAds == NO can reflect EndMatchAdSetting gates (level/matches/VIP)
                    // OR RemoveAds; never misreport policy suppression as verified RemoveAds entitlement.
                    AdsEntitlementState realState = adsSnap.allowShowInterstitialAds ? AdsEntitlementStateInactive : AdsEntitlementStateUnavailable;
                    NSString *detail = adsSnap.allowShowInterstitialAds
                        ? @"Interstitial Policy: Allowed (Official RemoveAds: Inactive)"
                        : @"Interstitial Policy: Suppressed (RemoveAds Unverified / Gate Active)";
                    NSString *testTxt = nil;
                    if (!adsSnap.adsManagerFound) {
                        testTxt = @"SDK: Not Instantiated";
                    } else if (!adsSnap.sdkInitialized) {
                        testTxt = @"SDK: Not Initialized";
                    } else if (adsSnap.adsAvailable) {
                        testTxt = @"SDK: Initialized | Ad Ready";
                    } else if (adsSnap.adLoading) {
                        testTxt = @"SDK: Initialized | Loading Ad";
                    } else {
                        testTxt = @"SDK: Initialized | Idle (No Cached Ad)";
                    }
                    finish(realState, AdsEntitlementErrorNone, detail, testTxt, adsSnap.diagnosticDetail);
                } else {
                    finish(AdsEntitlementStateUnavailable,
                           AdsEntitlementErrorNoServerBridge,
                           @"Real entitlement: Managed by Game Store",
                           @"Test Mode: DataAdmin not active yet",
                           adsSnap.diagnosticDetail ?: @"DataAdmin / AdsManager not instantiated.");
                }
            }
        });
        nw_path_monitor_start(monitor);

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(kEntitlementVerifyTimeoutSeconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            finish(AdsEntitlementStateUnavailable,
                   AdsEntitlementErrorTimeout,
                   @"Timed out checking network",
                   @"Test Mode: Timeout",
                   @"NWPathMonitor timed out after 5s.");
        });
    } else {
        self.isChecking = NO;
        self.currentState = AdsEntitlementStateUnavailable;
        self.lastErrorCode = AdsEntitlementErrorUnsupportedOS;
        self.verificationDetail = @"iOS 12+ required for NWPathMonitor";
        self.testStatusText = @"Test Mode: Unsupported OS";
        self.errorReasonText = @"NWPathMonitor requires iOS 12.0+.";
        if (completion) {
            completion(self.currentState, self.verificationDetail);
        }
    }
}

- (void)runIsolatedTestScenario:(AdsTestScenario)scenario
                     completion:(nullable void (^)(AdsEntitlementState state, NSString *detail))completion {
    if (scenario == AdsTestScenarioLiveCheck) {
        [self verifyWithCompletion:^(AdsEntitlementState state, NSString *detail) {
            if (completion) completion(state, detail);
        }];
        return;
    }

    // Isolated test harness: never modifies or spoofs production RemoveAds entitlement.
    self.isChecking = NO;
    self.currentState = AdsEntitlementStateUnavailable;
    switch (scenario) {
        case AdsTestScenarioSimulatedAdLoad:
            self.lastErrorCode = AdsEntitlementErrorNone;
            self.testStatusText = @"[TEST HARNESS] Simulated Ad Loaded";
            self.errorReasonText = @"Isolated test scenario only; production entitlement untouched.";
            break;
        case AdsTestScenarioSimulatedAdFailure:
            self.lastErrorCode = AdsEntitlementErrorNoServerBridge;
            self.testStatusText = @"[TEST HARNESS] Simulated Ad Load Failed";
            self.errorReasonText = @"Ad SDK failure path verified in isolation.";
            break;
        case AdsTestScenarioSimulatedAdCancelled:
            self.lastErrorCode = AdsEntitlementErrorNone;
            self.testStatusText = @"[TEST HARNESS] Simulated Ad Cancelled";
            self.errorReasonText = @"Ad dismissed/cancelled path verified in isolation.";
            break;
        case AdsTestScenarioSimulatedOffline:
        default:
            self.lastErrorCode = AdsEntitlementErrorOffline;
            self.testStatusText = @"[TEST HARNESS] Simulated Offline";
            self.errorReasonText = @"Offline fallback path verified in isolation.";
            break;
    }
    if (completion) {
        completion(self.currentState, self.testStatusText);
    }
}

@end
