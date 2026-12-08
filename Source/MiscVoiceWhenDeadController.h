#import <Foundation/Foundation.h>
#import "MiscModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscVoiceWhenDeadController : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, assign, readonly) MiscFeatureStatus status;
@property (nonatomic, copy, readonly) NSString *detail;

- (void)applyEnabled:(BOOL)enabled;
- (MiscFeatureStatus)evaluateTestScenarioWithPlayerDead:(BOOL)isDead
                                            hasSfuToken:(BOOL)hasSfuToken
                                            roomChannel:(NSString *)roomChannel;

@end

NS_ASSUME_NONNULL_END
