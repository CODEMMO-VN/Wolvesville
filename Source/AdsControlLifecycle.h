#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdsControlLifecycle : NSObject

+ (instancetype)sharedInstance;
- (void)startIfTargetApplication;

@end

NS_ASSUME_NONNULL_END
