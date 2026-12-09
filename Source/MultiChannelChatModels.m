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

- (BOOL)isChannelEnabled:(MultiChannelChatChannel)channel {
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
    self.villageEnabled = enabled;
    self.werewolfEnabled = enabled;
    self.jailorEnabled = enabled;
    self.moonLadyEnabled = enabled;
    self.hellEnabled = enabled;
}

- (BOOL)allChannelsEnabled {
    return self.villageEnabled && self.werewolfEnabled && self.jailorEnabled && self.moonLadyEnabled && self.hellEnabled;
}

- (NSUInteger)allowedChannelMask {
    NSUInteger mask = 0;
    if (self.villageEnabled) mask |= (1u << MultiChannelChatChannelPublic);
    if (self.werewolfEnabled) mask |= (1u << MultiChannelChatChannelWerewolves);
    if (self.jailorEnabled) mask |= (1u << MultiChannelChatChannelInJail);
    if (self.moonLadyEnabled) mask |= (1u << MultiChannelChatChannelInBed);
    if (self.hellEnabled) mask |= (1u << MultiChannelChatChannelHell);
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
