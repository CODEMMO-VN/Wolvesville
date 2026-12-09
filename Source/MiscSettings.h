#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MiscSettings : NSObject

@property (nonatomic, assign) NSInteger throwTargetSeatIndex;
@property (nonatomic, assign) BOOL spamThrowEnabled;
@property (nonatomic, copy) NSString *selectedThrowItemId;
@property (nonatomic, assign) NSTimeInterval spamIntervalSeconds;
@property (nonatomic, assign) BOOL removeFirstNightCurtainEnabled;

- (void)resetDefaults;
- (void)resetSpamIntervalDefault;

@end

NS_ASSUME_NONNULL_END
