#import "AdsEntitlementService.h"
#import <Network/Network.h>

static const NSTimeInterval kEntitlementVerifyTimeoutSeconds = 5.0;

@interface AdsEntitlementService ()
@property (nonatomic, assign, readwrite) AdsEntitlementState currentState;
@property (nonatomic, assign, readwrite) AdsEntitlementErrorCode lastErrorCode;
@property (nonatomic, assign, readwrite) BOOL isChecking;
@property (nonatomic, copy, readwrite) NSString *verificationDetail;
@end

@implementation AdsEntitlementService

- (instancetype)init {
    self = [super init];
    if (self) {
        _currentState = AdsEntitlementStateUnavailable;
        _lastErrorCode = AdsEntitlementErrorNone;
        _isChecking = NO;
        _verificationDetail = @"Not verified yet";
    }
    return self;
}

- (void)verifyWithCompletion:(void (^)(AdsEntitlementState state, NSString *detail))completion {
    if (self.isChecking) {
        return;
    }
    self.isChecking = YES;
    self.currentState = AdsEntitlementStateChecking;
    self.lastErrorCode = AdsEntitlementErrorNone;
    self.verificationDetail = @"Checking network and entitlement...";

    if (@available(iOS 12.0, *)) {
        nw_path_monitor_t monitor = nw_path_monitor_create();
        nw_path_monitor_set_queue(monitor, dispatch_get_main_queue());
        __weak typeof(self) weakSelf = self;
        __block BOOL handled = NO;

        void (^finish)(AdsEntitlementState, AdsEntitlementErrorCode, NSString *) = ^(AdsEntitlementState state, AdsEntitlementErrorCode err, NSString *detail) {
            if (handled) return;
            handled = YES;
            nw_path_monitor_cancel(monitor);
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;
            strongSelf.isChecking = NO;
            strongSelf.currentState = state;
            strongSelf.lastErrorCode = err;
            strongSelf.verificationDetail = detail;
            if (completion) {
                completion(strongSelf.currentState, strongSelf.verificationDetail);
            }
        };

        nw_path_monitor_set_update_handler(monitor, ^(nw_path_t _Nonnull path) {
            nw_path_status_t status = nw_path_get_status(path);
            if (status != nw_path_status_satisfied) {
                finish(AdsEntitlementStateUnavailable, AdsEntitlementErrorOffline, @"Offline: cannot reach PlayFab / hlo.vn");
            } else {
                // Standalone dylib does not hook IL2CPP DataAdmin::IsAllowShowInterstitialAds or spoof PlayFabCustomDataKey.RemoveAds.
                finish(AdsEntitlementStateUnavailable, AdsEntitlementErrorNoServerBridge, @"Standalone dylib: check Remove Ads inside game Store");
            }
        });
        nw_path_monitor_start(monitor);

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(kEntitlementVerifyTimeoutSeconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            finish(AdsEntitlementStateUnavailable, AdsEntitlementErrorTimeout, @"Timed out verifying network status");
        });
    } else {
        self.isChecking = NO;
        self.currentState = AdsEntitlementStateUnavailable;
        self.lastErrorCode = AdsEntitlementErrorUnsupportedOS;
        self.verificationDetail = @"iOS 12+ required for NWPathMonitor";
        if (completion) {
            completion(self.currentState, self.verificationDetail);
        }
    }
}

@end
