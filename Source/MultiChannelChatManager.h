#import <Foundation/Foundation.h>
#import "MultiChannelChatModels.h"
#import "MultiChannelChatRepository.h"

NS_ASSUME_NONNULL_BEGIN

@interface MultiChannelChatManager : NSObject

@property (nonatomic, strong, readonly) MultiChannelChatFilterPolicy *policy;
@property (nonatomic, strong, readonly) MultiChannelChatRepository *repository;
@property (nonatomic, assign, readonly) BOOL inMatch;
@property (nonatomic, assign, readonly) NSInteger channelChatJoined;
@property (nonatomic, assign, readonly) MultiChannelChatChannel activeLockedChannel;
@property (nonatomic, assign, readonly) BOOL lastFilterApplied;
@property (nonatomic, copy, readonly) NSString *diagnosticDetail;
@property (nonatomic, copy, nullable) void (^onStateUpdated)(void);

- (void)setChannel:(MultiChannelChatChannel)channel enabled:(BOOL)enabled;
- (void)setAllChannelsEnabled:(BOOL)enabled;
- (void)resetToDefaults;
- (void)startLiveSyncIfNeeded;
- (void)stopLiveSync;
- (void)syncNow;
- (void)clearSessionForReason:(NSString *)reason;
- (NSArray<MultiChannelChatMessage *> *)filteredMessages;
- (NSString *)channelStatusSummaryForChannel:(MultiChannelChatChannel)channel;
- (NSString *)overallStatusSummary;

@end

NS_ASSUME_NONNULL_END
