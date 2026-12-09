#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Mirrors VoiceChannel.Type (TypeDefIndex: 5993) from Wolvesville v5.40.1196
typedef NS_ENUM(NSInteger, MultiChannelChatChannel) {
    MultiChannelChatChannelNone = 1,
    MultiChannelChatChannelPublic = 2,      // Village
    MultiChannelChatChannelWerewolves = 3,  // Werewolf
    MultiChannelChatChannelInJail = 4,      // Jailor
    MultiChannelChatChannelInBed = 5,       // Moon Lady
    MultiChannelChatChannelHell = 6,        // Hell
    MultiChannelChatChannelPwf = 7
};

typedef NS_ENUM(NSInteger, MultiChannelChatDataStatus) {
    MultiChannelChatDataStatusNoAuthorizedData = 0,
    MultiChannelChatDataStatusAuthorizedLiveData,
    MultiChannelChatDataStatusAuthorizedFixtureData
};

@interface MultiChannelChatMessage : NSObject

@property (nonatomic, copy, readonly) NSString *messageKey;
@property (nonatomic, copy, nullable, readonly) NSString *messageId;
@property (nonatomic, copy, nullable, readonly) NSString *playerId;
@property (nonatomic, copy, nullable, readonly) NSString *senderName;
@property (nonatomic, assign, readonly) NSInteger seatIndex;
@property (nonatomic, assign, readonly) MultiChannelChatChannel channel;
@property (nonatomic, assign, readonly) NSInteger logChatType;
@property (nonatomic, assign, readonly) NSInteger stage;
@property (nonatomic, assign, readonly) long long timestamp;
@property (nonatomic, copy, readonly) NSString *content;
@property (nonatomic, assign, readonly) BOOL isDead;
@property (nonatomic, assign, readonly) BOOL isAuthorizedSource;
@property (nonatomic, assign, readonly) MultiChannelChatDataStatus dataStatus;
@property (nonatomic, assign, readonly) NSUInteger occurrenceIndex;

- (instancetype)initWithMessageId:(nullable NSString *)messageId
                         playerId:(nullable NSString *)playerId
                       senderName:(nullable NSString *)senderName
                        seatIndex:(NSInteger)seatIndex
                          channel:(MultiChannelChatChannel)channel
                      logChatType:(NSInteger)logChatType
                            stage:(NSInteger)stage
                        timestamp:(long long)timestamp
                          content:(NSString *)content
                           isDead:(BOOL)isDead
               isAuthorizedSource:(BOOL)isAuthorizedSource
                       dataStatus:(MultiChannelChatDataStatus)dataStatus
                  occurrenceIndex:(NSUInteger)occurrenceIndex;

@end

@interface MultiChannelChatFilterPolicy : NSObject

@property (nonatomic, assign) BOOL villageEnabled;
@property (nonatomic, assign) BOOL werewolfEnabled;
@property (nonatomic, assign) BOOL jailorEnabled;
@property (nonatomic, assign) BOOL moonLadyEnabled;
@property (nonatomic, assign) BOOL hellEnabled;
@property (nonatomic, assign) MultiChannelChatChannel lockedChannel;

+ (instancetype)defaultPolicy;
+ (NSArray<NSNumber *> *)supportedChannels;
+ (BOOL)isLockableChannel:(MultiChannelChatChannel)channel;
+ (NSString *)displayNameForChannel:(MultiChannelChatChannel)channel;
+ (NSString *)enumNameForChannel:(MultiChannelChatChannel)channel;

- (BOOL)isChannelLocked:(MultiChannelChatChannel)channel;
- (void)updateLockedChannel:(MultiChannelChatChannel)channel;
- (BOOL)rawToggleStateForChannel:(MultiChannelChatChannel)channel;
- (BOOL)isChannelEnabled:(MultiChannelChatChannel)channel;
- (BOOL)shouldDisplayMessage:(MultiChannelChatMessage *)message;
- (void)setChannel:(MultiChannelChatChannel)channel enabled:(BOOL)enabled;
- (void)setAllEnabled:(BOOL)enabled;
- (void)resetToDefaults;
- (BOOL)allChannelsEnabled;
- (NSUInteger)allowedChannelMask;
- (NSString *)enabledSummary;

@end

NS_ASSUME_NONNULL_END
