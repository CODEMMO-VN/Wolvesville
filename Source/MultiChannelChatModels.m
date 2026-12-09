#import "MultiChannelChatModels.h"

@implementation MultiChannelChatMessage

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
                  occurrenceIndex:(NSUInteger)occurrenceIndex {
    self = [super init];
    if (self) {
        _messageId = [messageId copy];
        _playerId = [playerId copy];
        _senderName = [senderName copy];
        _seatIndex = seatIndex;
        _channel = channel;
        _logChatType = logChatType;
        _stage = stage;
        _timestamp = timestamp;
        _content = [content copy] ?: @"";
        _isDead = isDead;
        _isAuthorizedSource = isAuthorizedSource;
        _dataStatus = dataStatus;
        _occurrenceIndex = occurrenceIndex;

        if (_messageId.length > 0) {
            _messageKey = [NSString stringWithFormat:@"id:%@|ch:%ld", _messageId, (long)_channel];
        } else {
            _messageKey = [NSString stringWithFormat:@"ch:%ld|seat:%ld|pid:%@|ts:%lld|type:%ld|occ:%lu|txt:%@",
                           (long)_channel,
                           (long)_seatIndex,
                           _playerId ?: @"",
                           _timestamp,
                           (long)_logChatType,
                           (unsigned long)_occurrenceIndex,
                           _content];
        }
    }
    return self;
}

@end

@implementation MultiChannelChatFilterPolicy

+ (instancetype)defaultPolicy {
    MultiChannelChatFilterPolicy *policy = [[MultiChannelChatFilterPolicy alloc] init];
    [policy resetToDefaults];
    return policy;
}

+ (NSArray<NSNumber *> *)supportedChannels {
    return @[
        @(MultiChannelChatChannelPublic),
        @(MultiChannelChatChannelWerewolves),
        @(MultiChannelChatChannelInJail),
        @(MultiChannelChatChannelInBed),
        @(MultiChannelChatChannelHell)
    ];
}

+ (BOOL)isLockableChannel:(MultiChannelChatChannel)channel {
    return (channel >= MultiChannelChatChannelPublic && channel <= MultiChannelChatChannelHell);
}

+ (NSString *)displayNameForChannel:(MultiChannelChatChannel)channel {
    switch (channel) {
        case MultiChannelChatChannelPublic: return @"Village";
        case MultiChannelChatChannelWerewolves: return @"Werewolf";
        case MultiChannelChatChannelInJail: return @"Jailor";
        case MultiChannelChatChannelInBed: return @"Moon Lady";
        case MultiChannelChatChannelHell: return @"Hell";
        case MultiChannelChatChannelPwf: return @"PWF";
        case MultiChannelChatChannelNone:
        default: return @"System";
    }
}

+ (NSString *)enumNameForChannel:(MultiChannelChatChannel)channel {
    switch (channel) {
        case MultiChannelChatChannelPublic: return @"Public";
        case MultiChannelChatChannelWerewolves: return @"Werewolves";
        case MultiChannelChatChannelInJail: return @"InJail";
        case MultiChannelChatChannelInBed: return @"InBed";
        case MultiChannelChatChannelHell: return @"Hell";
        case MultiChannelChatChannelPwf: return @"pwf";
        case MultiChannelChatChannelNone:
        default: return @"None";
    }
}

- (void)resetToDefaults {
    self.villageEnabled = YES;
    self.werewolfEnabled = NO;
    self.jailorEnabled = NO;
    self.moonLadyEnabled = NO;
    self.hellEnabled = NO;
}

- (BOOL)isChannelLocked:(MultiChannelChatChannel)channel {
    return ([MultiChannelChatFilterPolicy isLockableChannel:self.lockedChannel] && self.lockedChannel == channel);
}

- (void)updateLockedChannel:(MultiChannelChatChannel)channel {
    if ([MultiChannelChatFilterPolicy isLockableChannel:channel]) {
        self.lockedChannel = channel;
    } else {
        // Do not guess or fall back to Village when channel is unknown/invalid/None/pwf
        self.lockedChannel = 0;
    }
}

- (BOOL)rawToggleStateForChannel:(MultiChannelChatChannel)channel {
    switch (channel) {
        case MultiChannelChatChannelPublic: return self.villageEnabled;
        case MultiChannelChatChannelWerewolves: return self.werewolfEnabled;
        case MultiChannelChatChannelInJail: return self.jailorEnabled;
        case MultiChannelChatChannelInBed: return self.moonLadyEnabled;
        case MultiChannelChatChannelHell: return self.hellEnabled;
        case MultiChannelChatChannelNone:
        case MultiChannelChatChannelPwf:
        default:
            // Do not misclassify None (1) or pwf (7) as one of the 5 user channels
            return NO;
    }
}

- (BOOL)isChannelEnabled:(MultiChannelChatChannel)channel {
    if ([self isChannelLocked:channel]) {
        return YES;
    }
    return [self rawToggleStateForChannel:channel];
}

- (BOOL)shouldDisplayMessage:(MultiChannelChatMessage *)message {
    if (!message || !message.isAuthorizedSource) {
        return NO;
    }
    if ([self isChannelEnabled:message.channel]) {
        return YES;
    }
    // Preserve non-chat game system/stage/death/revive announcements (InGameLogChatType 3..9)
    // when Village main chat is enabled and channel is None (1) or unset (0)
    if ((message.channel == MultiChannelChatChannelNone || message.channel == 0) &&
        message.logChatType >= 3 && message.logChatType <= 9) {
        return self.villageEnabled;
    }
    return NO;
}

- (void)setChannel:(MultiChannelChatChannel)channel enabled:(BOOL)enabled {
    if ([self isChannelLocked:channel] && !enabled) {
        return;
    }
    switch (channel) {
        case MultiChannelChatChannelPublic: self.villageEnabled = enabled; break;
        case MultiChannelChatChannelWerewolves: self.werewolfEnabled = enabled; break;
        case MultiChannelChatChannelInJail: self.jailorEnabled = enabled; break;
        case MultiChannelChatChannelInBed: self.moonLadyEnabled = enabled; break;
        case MultiChannelChatChannelHell: self.hellEnabled = enabled; break;
        default: break;
    }
}

- (void)setAllEnabled:(BOOL)enabled {
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        [self setChannel:(MultiChannelChatChannel)[chNum integerValue] enabled:enabled];
    }
}

- (BOOL)allChannelsEnabled {
    return [self isChannelEnabled:MultiChannelChatChannelPublic] &&
           [self isChannelEnabled:MultiChannelChatChannelWerewolves] &&
           [self isChannelEnabled:MultiChannelChatChannelInJail] &&
           [self isChannelEnabled:MultiChannelChatChannelInBed] &&
           [self isChannelEnabled:MultiChannelChatChannelHell];
}

- (NSUInteger)allowedChannelMask {
    NSUInteger mask = 0;
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];
        if ([self isChannelEnabled:ch]) {
            mask |= (1u << ch);
        }
    }
    return mask;
}

- (NSString *)enabledSummary {
    NSMutableArray<NSString *> *active = [NSMutableArray array];
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];
        if ([self isChannelEnabled:ch]) {
            [active addObject:[MultiChannelChatFilterPolicy displayNameForChannel:ch]];
        }
    }
    if (active.count == 0) {
        return @"None";
    }
    return [active componentsJoinedByString:@" + "];
}

@end
