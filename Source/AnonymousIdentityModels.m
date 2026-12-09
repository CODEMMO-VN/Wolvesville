#import "AnonymousIdentityModels.h"

@implementation AnonymousIdentityEntry

- (instancetype)init {
    self = [super init];
    if (self) {
        _rawSeatIndex = -1;
        _displaySeatNumber = 0;
        _senderId = @"";
        _senderName = @"Unknown";
        _status = AnonymousIdentityStatusServerMasked;
    }
    return self;
}

- (NSString *)channelLabel {
    switch (self.channel) {
        case 2: return @"Public";
        case 3: return @"Werewolf";
        case 4: return @"InJail";
        case 5: return @"InBed";
        case 6: return @"Hell";
        default: return [NSString stringWithFormat:@"Ch(%ld)", (long)self.channel];
    }
}

- (NSString *)formattedSummary {
    if (self.status == AnonymousIdentityStatusResolved && self.displaySeatNumber > 0) {
        return [NSString stringWithFormat:@"[%@] Seat %ld (%@)",
                [self channelLabel], (long)self.displaySeatNumber, self.senderName ?: @"Sender"];
    }
    if (self.status == AnonymousIdentityStatusUnmapped) {
        return [NSString stringWithFormat:@"[%@] Unmapped (id=%@)",
                [self channelLabel], self.senderId.length > 0 ? self.senderId : @"none"];
    }
    return [NSString stringWithFormat:@"[%@] Server Masked (seatIdx=-1)", [self channelLabel]];
}

@end
