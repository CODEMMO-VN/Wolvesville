#import <Foundation/Foundation.h>
#import "AnonymousIdentityModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface AnonymousIdentityManager : NSObject

@property (nonatomic, assign, readonly) BOOL enabled;
@property (nonatomic, copy, readonly) NSArray<AnonymousIdentityEntry *> *recentEntries;
@property (nonatomic, copy, readonly) NSString *statusDetail;
@property (nonatomic, copy, nullable) void (^onStateUpdated)(void);

- (void)setAnonymousIdentityEnabled:(BOOL)enabled;
- (void)startWatcherIfNeeded;
- (void)refreshNow;
- (void)stopWatcherForReason:(NSString *)reason;
- (NSString *)summaryStatusText;

@end

NS_ASSUME_NONNULL_END
