#import <Foundation/Foundation.h>
#import "MiscModels.h"
#import "MiscSettings.h"
#import "MiscVoiceWhenDeadController.h"
#import "MiscVoiceWhenMutedController.h"
#import "MiscIdxToController.h"
#import "MiscThrowItemController.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscManager : NSObject

@property (nonatomic, strong, readonly) MiscSettings *settings;
@property (nonatomic, strong, readonly) MiscVoiceWhenDeadController *voiceDeadController;
@property (nonatomic, strong, readonly) MiscVoiceWhenMutedController *voiceMutedController;
@property (nonatomic, strong, readonly) MiscIdxToController *idxToController;
@property (nonatomic, strong, readonly) MiscThrowItemController *throwItemController;

- (void)setVoiceWhenDeadEnabled:(BOOL)enabled;
- (void)setVoiceWhenMutedEnabled:(BOOL)enabled;
- (void)setIdxToSeatIndex:(NSInteger)seatIdxTo;
- (void)setSpamThrowEnabled:(BOOL)enabled;
- (void)stopActiveTestsForReason:(NSString *)reason;
- (NSString *)summaryStatusText;

@end

NS_ASSUME_NONNULL_END
