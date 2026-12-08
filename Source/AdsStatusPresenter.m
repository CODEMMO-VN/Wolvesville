#import "AdsStatusPresenter.h"

@interface AdsStatusPresenter ()
@property (nonatomic, copy, readwrite) NSString *currentAdStatus;
@property (nonatomic, copy, readwrite) NSString *interstitialStatus;
@property (nonatomic, copy, readwrite) NSString *rewardedStatus;
@property (nonatomic, copy, readwrite) NSString *lastUpdatedString;
@end

@implementation AdsStatusPresenter

- (instancetype)init {
    self = [super init];
    if (self) {
        _currentAdStatus = @"Idle (No SDK hook attached)";
        _interstitialStatus = @"Managed by DataAdmin";
        _rewardedStatus = @"Opt-in only";
        [self refreshTimestamp];
    }
    return self;
}

- (void)updateAdStatus:(NSString *)current
          interstitial:(NSString *)interstitial
              rewarded:(NSString *)rewarded {
    self.currentAdStatus = current;
    self.interstitialStatus = interstitial;
    self.rewardedStatus = rewarded;
    [self refreshTimestamp];
}

- (void)refreshTimestamp {
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        [fmt setDateFormat:@"HH:mm:ss"];
    });
    self.lastUpdatedString = [fmt stringFromDate:[NSDate date]];
}

- (NSString *)labelForEntitlementState:(AdsEntitlementState)state {
    switch (state) {
        case AdsEntitlementStateActive: return @"Active";
        case AdsEntitlementStateInactive: return @"Inactive";
        case AdsEntitlementStateChecking: return @"Checking";
        case AdsEntitlementStateUnavailable:
        default: return @"Unavailable";
    }
}

@end
