#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MiscSettings : NSObject

@property (nonatomic, assign) BOOL voiceWhenDeadEnabled;
@property (nonatomic, assign) BOOL voiceWhenMutedEnabled;
@property (nonatomic, assign) NSInteger idxToSeatIndex;
@property (nonatomic, assign) BOOL spamThrowEnabled;

- (void)resetDefaults;

@end

NS_ASSUME_NONNULL_END
