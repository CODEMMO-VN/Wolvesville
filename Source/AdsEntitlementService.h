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

@interface AdsEntitlementService : NSObject

@property (nonatomic, assign) BOOL adsControlEnabled;
@property (nonatomic, assign, readonly) AdsEntitlementState currentState;
@property (nonatomic, assign, readonly) AdsEntitlementErrorCode lastErrorCode;
@property (nonatomic, assign, readonly) BOOL isChecking;
@property (nonatomic, copy, readonly) NSString *verificationDetail;
@property (nonatomic, copy, readonly) NSString *testStatusText;
@property (nonatomic, copy, readonly) NSString *errorReasonText;

- (void)verifyWithCompletion:(void (^)(AdsEntitlementState state, NSString *detail))completion;

@end

NS_ASSUME_NONNULL_END
