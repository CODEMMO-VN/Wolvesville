#import <Foundation/Foundation.h>
#import "F002OutToHomeModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface F002OutToHomeManager : NSObject

@property (nonatomic, assign, readonly) F002OutToHomeStatus status;
@property (nonatomic, assign, readonly) F002OutToHomeState flowState;
@property (nonatomic, copy, readonly) NSString *statusDetail;
@property (nonatomic, copy, readonly) NSString *backendFleeClassification;
@property (nonatomic, strong, readonly, nullable) F002MatchSnapshot *lastSnapshot;
@property (nonatomic, copy, nullable) void (^onStateUpdated)(void);

- (F002MatchSnapshot *)captureMatchState;
- (void)triggerOutToHomeWithCompletion:(nullable void (^)(BOOL dispatched, NSString *detail))completion;
- (void)observeLifecycleEventCode:(NSString *)eventCode detail:(NSString *)detail;
- (void)cancelActiveFlowForReason:(NSString *)reason;
- (NSString *)summaryStatusText;

@end

NS_ASSUME_NONNULL_END
