#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AnonymousIdentityResolutionStatus) {
    AnonymousIdentityStatusResolved = 0,
    AnonymousIdentityStatusServerMasked = 1,
    AnonymousIdentityStatusUnmapped = 2
};

@interface AnonymousIdentityEntry : NSObject

@property (nonatomic, assign) NSInteger channel;
@property (nonatomic, assign) NSInteger rawSeatIndex;
@property (nonatomic, assign) NSInteger displaySeatNumber;
@property (nonatomic, copy) NSString *senderId;
@property (nonatomic, copy) NSString *senderName;
@property (nonatomic, assign) BOOL isHideSeat;
@property (nonatomic, assign) AnonymousIdentityResolutionStatus status;

- (NSString *)channelLabel;
- (NSString *)formattedSummary;

@end

NS_ASSUME_NONNULL_END
