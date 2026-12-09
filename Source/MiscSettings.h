#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MiscSettings : NSObject

@property (nonatomic, assign) NSInteger throwTargetSeatIndex;
@property (nonatomic, assign) BOOL spamThrowEnabled;
@property (nonatomic, assign) BOOL removeFirstNightCurtainEnabled;

- (void)resetDefaults;

@end

NS_ASSUME_NONNULL_END
