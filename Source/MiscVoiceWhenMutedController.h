#import <Foundation/Foundation.h>
#import "MiscModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscVoiceWhenMutedController : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, assign, readonly) MiscFeatureStatus status;
@property (nonatomic, copy, readonly) NSString *detail;

- (void)applyEnabled:(BOOL)enabled;

@end

NS_ASSUME_NONNULL_END
