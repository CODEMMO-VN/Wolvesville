#import "AdsControlLifecycle.h"

__attribute__((constructor))
static void AdsControlDylibInit(void) {
    @autoreleasepool {
        [[AdsControlLifecycle sharedInstance] startIfTargetApplication];
    }
}
