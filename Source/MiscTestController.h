#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, MiscFeatureStatus) {
    MiscFeatureStatusDisabled = 0,
    MiscFeatureStatusEnabled,
    MiscFeatureStatusUnavailable,
    MiscFeatureStatusError
};

@interface MiscTestController : NSObject

@property (nonatomic, assign) BOOL voiceWhenDeadEnabled;
@property (nonatomic, assign) BOOL voiceWhenMutedEnabled;
@property (nonatomic, assign) NSInteger idxToSeatIndex; // seatIdxTo (1..16)
@property (nonatomic, assign) BOOL spamThrowEnabled;

@property (nonatomic, assign, readonly) MiscFeatureStatus voiceWhenDeadStatus;
@property (nonatomic, assign, readonly) MiscFeatureStatus voiceWhenMutedStatus;
@property (nonatomic, assign, readonly) MiscFeatureStatus spamThrowStatus;

@property (nonatomic, copy, readonly) NSString *voiceWhenDeadDetail;
@property (nonatomic, copy, readonly) NSString *voiceWhenMutedDetail;
@property (nonatomic, copy, readonly) NSString *spamThrowDetail;

+ (NSString *)labelForStatus:(MiscFeatureStatus)status;
- (void)stopActiveTestsForReason:(NSString *)reason;

@end

NS_ASSUME_NONNULL_END
