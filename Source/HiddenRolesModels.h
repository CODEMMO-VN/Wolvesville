#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, HiddenRoleVerificationStatus) {
    HiddenRoleStatusUnknown = 0,
    HiddenRoleStatusPending,
    HiddenRoleStatusVerified,
    HiddenRoleStatusStale,
    HiddenRoleStatusError,
    HiddenRoleStatusServerProtected
};

typedef NS_ENUM(NSInteger, HiddenRoleMatchState) {
    HiddenRoleMatchStateLobby = 0,
    HiddenRoleMatchStateWaiting,
    HiddenRoleMatchStateRolePick,
    HiddenRoleMatchStateNight,
    HiddenRoleMatchStateDay,
    HiddenRoleMatchStateVoting,
    HiddenRoleMatchStateEnd
};

@interface HiddenRolePlayerRecord : NSObject

@property (nonatomic, copy) NSString *playerId;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, copy) NSString *roleId;
@property (nonatomic, copy) NSString *roleDisplayName;
@property (nonatomic, copy) NSString *faction;
@property (nonatomic, copy) NSString *roleAbility;
@property (nonatomic, copy) NSString *roleStatus;
@property (nonatomic, copy) NSString *dataSource;
@property (nonatomic, copy) NSString *matchId;
@property (nonatomic, strong) NSDate *timestamp;
@property (nonatomic, assign) BOOL isLocalPlayer;
@property (nonatomic, assign) HiddenRoleVerificationStatus verificationStatus;

+ (NSString *)labelForVerificationStatus:(HiddenRoleVerificationStatus)status;
+ (NSString *)labelForMatchState:(HiddenRoleMatchState)state;
+ (NSString *)roleNameForGangCodeValue:(id _Nullable)gangCodeValue;
+ (NSString *)roleNameForRoleCode:(int32_t)roleCode;

@end

NS_ASSUME_NONNULL_END
