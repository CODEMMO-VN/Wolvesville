#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MiscSettings : NSObject

@property (nonatomic, assign) NSInteger throwTargetSeatIndex;
@property (nonatomic, assign) BOOL spamThrowEnabled;

- (void)resetDefaults;

@end

NS_ASSUME_NONNULL_END
