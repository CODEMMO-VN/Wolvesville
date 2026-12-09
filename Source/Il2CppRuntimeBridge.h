#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"
#import "MiscModels.h"
#import "MultiChannelChatModels.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, Il2CppBridgeState) {
    Il2CppBridgeStateNotInitialized = 0,
    Il2CppBridgeStateWaitingForIl2Cpp,
    Il2CppBridgeStateClassNotFound,
    Il2CppBridgeStateMethodNotFound,
    Il2CppBridgeStateFieldNotFound,
    Il2CppBridgeStateSignatureMismatch,
    Il2CppBridgeStateInvalidObject,
    Il2CppBridgeStateRuntimeReady,
    Il2CppBridgeStateExecutionFailed,
    Il2CppBridgeStateExecutionConfirmed
};

@interface Il2CppLiveMatchSnapshot : NSObject
@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, copy, nullable) NSString *matchId;
@property (nonatomic, assign) HiddenRoleMatchState matchState;
@property (nonatomic, copy) NSArray<HiddenRolePlayerRecord *> *players;
@property (nonatomic, assign) BOOL localPlayerDead;
@property (nonatomic, assign) BOOL localPlayerSilencerMuted;
@property (nonatomic, assign) NSInteger voiceChannelJoined;
@property (nonatomic, copy) NSString *diagnosticDetail;
@end

@interface Il2CppLiveAdsSnapshot : NSObject
@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL dataAdminFound;
@property (nonatomic, assign) BOOL adsManagerFound;
@property (nonatomic, assign) BOOL sdkInitialized;
@property (nonatomic, assign) BOOL adLoading;
@property (nonatomic, assign) BOOL allowShowInterstitialAds;
@property (nonatomic, assign) BOOL adsAvailable;
@property (nonatomic, copy) NSString *diagnosticDetail;
@end

@interface Il2CppThrowItemDiagnosticSnapshot : NSObject
@property (nonatomic, assign) ThrowItemDiagnosticCode diagnosticCode;
@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, assign) NSInteger localSeatIndex;
@property (nonatomic, assign) NSInteger targetSeatIndex;
@property (nonatomic, copy, nullable) NSString *selectedItemId;
@property (nonatomic, copy, nullable) NSString *selectedItemName;
@property (nonatomic, assign) NSInteger ownedQuantity;
@property (nonatomic, assign) BOOL actionInvoked;
@property (nonatomic, copy) NSString *diagnosticDetail;
@end

@interface Il2CppLiveChatSnapshot : NSObject
@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, assign) BOOL chatControllerFound;
@property (nonatomic, assign) NSInteger channelChatJoined;
@property (nonatomic, copy) NSArray<MultiChannelChatMessage *> *messages;
@property (nonatomic, assign) BOOL filterApplied;
@property (nonatomic, assign) NSUInteger visibleRowCount;
@property (nonatomic, assign) NSUInteger totalTrackedRowCount;
@property (nonatomic, copy) NSString *diagnosticDetail;
@end

@interface Il2CppRuntimeBridge : NSObject

@property (nonatomic, assign, readonly) Il2CppBridgeState lastBridgeState;

+ (instancetype)sharedBridge;
+ (NSString *)labelForBridgeState:(Il2CppBridgeState)state;
- (Il2CppLiveMatchSnapshot *)captureLiveMatchSnapshot;
- (Il2CppLiveAdsSnapshot *)captureLiveAdsDiagnostics;
- (NSUInteger)applyPlayerCardRoleIndicatorsWithAuthorizedRoles:(NSDictionary<NSString *, NSNumber *> *)authorizedRoleCodesByPlayerId
                                                 trackedCards:(NSMutableDictionary<NSString *, NSMutableDictionary *> *)trackedCards;
- (void)clearTrackedPlayerCardRoleIndicators:(NSMutableDictionary<NSString *, NSMutableDictionary *> *)trackedCards;
- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow;
- (Il2CppLiveChatSnapshot *)captureLiveChatSnapshotWithAllowedChannelMask:(NSUInteger)allowedChannelMask
                                                              applyFilter:(BOOL)applyFilter;
- (void)clearTrackedChatHandles;

@end

NS_ASSUME_NONNULL_END
