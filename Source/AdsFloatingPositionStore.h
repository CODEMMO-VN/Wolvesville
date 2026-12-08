#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdsFloatingPositionStore : NSObject

- (CGPoint)loadNormalizedPosition;
- (void)saveNormalizedPosition:(CGPoint)normalizedPoint;
- (void)resetPosition;

@end

@interface AdsControlSettings : NSObject

@property (nonatomic, assign) BOOL launcherVisible;
@property (nonatomic, assign) CGFloat launcherSize;
@property (nonatomic, assign) CGFloat menuOpacity;
@property (nonatomic, assign) BOOL isDarkTheme;
@property (nonatomic, assign) BOOL adsControlEnabled;
@property (nonatomic, assign) BOOL showAllPlayerRoles;
@property (nonatomic, assign) BOOL miscVoiceWhenDead;
@property (nonatomic, assign) BOOL miscVoiceWhenMuted;
@property (nonatomic, assign) NSInteger miscIdxTo;
@property (nonatomic, assign) BOOL miscSpamThrow;

- (instancetype)init;
- (void)resetDefaults;

@end

NS_ASSUME_NONNULL_END
