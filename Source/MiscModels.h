#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, MiscFeatureStatus) {
    MiscFeatureStatusDisabled = 0,
    MiscFeatureStatusEnabled,
    MiscFeatureStatusUnavailable,
    MiscFeatureStatusError
};

typedef NS_ENUM(NSInteger, ThrowItemDiagnosticCode) {
    ThrowItemDiagModuleDisabled = 0,
    ThrowItemDiagIl2CppNotReady,
    ThrowItemDiagClassNotResolved,
    ThrowItemDiagMethodNotResolved,
    ThrowItemDiagFieldNotResolved,
    ThrowItemDiagInvalidMatchState,
    ThrowItemDiagItemNotAvailable,
    ThrowItemDiagInvalidTarget,
    ThrowItemDiagActionRejected,
    ThrowItemDiagActionSucceeded,
    ThrowItemDiagUnknownFailure
};

typedef NS_ENUM(NSInteger, ThrowItemSendStage) {
    ThrowItemStageIdle = 0,
    ThrowItemStageRequestSent,
    ThrowItemStageServerConfirmed,
    ThrowItemStageVisualRendered,
    ThrowItemStageRejected
};

@interface ThrowItemCatalogEntry : NSObject
@property (nonatomic, copy) NSString *itemId;
@property (nonatomic, copy) NSString *itemName;
@property (nonatomic, copy) NSString *itemInstanceId;
@property (nonatomic, assign) NSInteger owned;
@property (nonatomic, assign) NSInteger quantity;
@property (nonatomic, assign) BOOL isGift;
- (NSInteger)availableCount;
- (NSString *)displayLabel;
@end

@interface MiscModels : NSObject

+ (NSString *)labelForStatus:(MiscFeatureStatus)status;
+ (NSString *)labelForDiagnosticCode:(ThrowItemDiagnosticCode)code;
+ (NSString *)labelForSendStage:(ThrowItemSendStage)stage;

@end

NS_ASSUME_NONNULL_END
