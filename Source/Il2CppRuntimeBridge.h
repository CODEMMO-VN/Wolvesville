#import <Foundation/Foundation.h>
#import "MiscModels.h"
#import "MultiChannelChatModels.h"
#import "F002OutToHomeModels.h"
#import "AnonymousIdentityModels.h"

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
@property (nonatomic, assign) ThrowItemSendStage sendStage;
@property (nonatomic, assign) BOOL il2cppLoaded;
@property (nonatomic, assign) BOOL inMatch;
@property (nonatomic, assign) NSInteger localSeatIndex;
@property (nonatomic, assign) NSInteger targetSeatIndex;
@property (nonatomic, assign) NSInteger localZeroBasedSeatIndex;
@property (nonatomic, assign) NSInteger targetZeroBasedSeatIndex;
@property (nonatomic, copy, nullable) NSString *selectedItemId;
@property (nonatomic, copy, nullable) NSString *selectedItemName;
@property (nonatomic, assign) NSInteger ownedQuantity;
@property (nonatomic, assign) BOOL actionInvoked;
@property (nonatomic, assign) BOOL visualDispatched;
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
- (Il2CppLiveAdsSnapshot *)captureLiveAdsDiagnostics;
- (NSArray<ThrowItemCatalogEntry *> *)fetchAvailableThrowItems;
- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow;
- (Il2CppThrowItemDiagnosticSnapshot *)inspectOrExecuteThrowItemWithEnabled:(BOOL)enabled
                                                            targetSeatIndex:(NSInteger)targetSeatIdx
                                                             selectedItemId:(nullable NSString *)selectedItemId
                                               executeSingleAuthorizedThrow:(BOOL)executeThrow;
- (Il2CppLiveChatSnapshot *)captureLiveChatSnapshotWithAllowedChannelMask:(NSUInteger)allowedChannelMask
                                                              applyFilter:(BOOL)applyFilter;
- (void)clearTrackedChatHandles;
- (BOOL)applyFirstNightCurtainRemovalWithEnabled:(BOOL)enabled
                                    updatedCount:(NSUInteger *_Nullable)updatedCount
                                diagnosticDetail:(NSString * _Nullable * _Nullable)diagnosticDetail;
- (F002MatchSnapshot *)captureF002MatchStateSnapshot;
- (BOOL)executeF002OutToHomeWithoutQuitMessageWithSnapshot:(F002MatchSnapshot * _Nullable * _Nullable)snapshotOut
                                          diagnosticDetail:(NSString * _Nullable * _Nullable)detailOut;
- (NSArray<AnonymousIdentityEntry *> *)inspectAndApplyAnonymousIdentityDisplayWithEnabled:(BOOL)enabled
                                                                         diagnosticDetail:(NSString * _Nullable * _Nullable)detailOut;
- (void)restoreAnonymousIdentityMaskIfNeeded;

@end

NS_ASSUME_NONNULL_END
