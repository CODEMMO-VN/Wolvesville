#import <Foundation/Foundation.h>
#import "AdsEntitlementService.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdsStatusPresenter : NSObject

@property (nonatomic, copy, readonly) NSString *currentAdStatus;
@property (nonatomic, copy, readonly) NSString *interstitialStatus;
@property (nonatomic, copy, readonly) NSString *rewardedStatus;
@property (nonatomic, copy, readonly) NSString *lastUpdatedString;

- (void)updateAdStatus:(NSString *)current
          interstitial:(NSString *)interstitial
              rewarded:(NSString *)rewarded;
- (void)refreshTimestamp;
- (NSString *)labelForEntitlementState:(AdsEntitlementState)state;

@end

NS_ASSUME_NONNULL_END
