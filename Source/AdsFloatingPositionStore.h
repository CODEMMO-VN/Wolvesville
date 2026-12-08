#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdsFloatingPositionStore : NSObject

- (CGPoint)loadNormalizedPosition;
- (void)saveNormalizedPosition:(CGPoint)normalizedPoint;

@end

@interface AdsControlSettings : NSObject

@property (nonatomic, assign) BOOL launcherVisible;
- (instancetype)init;

@end

NS_ASSUME_NONNULL_END
