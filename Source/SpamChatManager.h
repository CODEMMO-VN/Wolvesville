#import <Foundation/Foundation.h>
#import "SpamChatModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface SpamChatManager : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, copy, readonly) NSString *messageContent;
@property (nonatomic, assign, readonly) NSInteger repeatCount;
@property (nonatomic, assign, readonly) NSTimeInterval intervalSeconds;
@property (nonatomic, assign, readonly) NSInteger confirmedCount;
@property (nonatomic, assign, readonly) NSInteger dispatchedCount;
@property (nonatomic, assign, readonly) SpamChatStatus status;
@property (nonatomic, assign, readonly) SpamChatDeliveryStage lastDeliveryStage;
@property (nonatomic, copy, readonly) NSString *statusReason;
@property (nonatomic, copy, nullable) void (^onStateUpdated)(void);

- (void)setMessageContent:(NSString *)messageContent;
- (void)setRepeatCount:(NSInteger)repeatCount;
- (void)setIntervalSeconds:(NSTimeInterval)intervalSeconds;
- (void)setSpamChatEnabled:(BOOL)enabled;
- (void)stopWithReason:(NSString *)reason;
- (void)handleEnvironmentInterruptedWithReason:(NSString *)reason;

@end

NS_ASSUME_NONNULL_END
