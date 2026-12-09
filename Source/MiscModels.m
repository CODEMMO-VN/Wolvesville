#import "MiscModels.h"

#import "MiscModels.h"

@implementation ThrowItemCatalogEntry

- (instancetype)init {
    self = [super init];
    if (self) {
        _itemId = @"";
        _itemName = @"";
        _itemInstanceId = @"";
    }
    return self;
}

- (NSInteger)availableCount {
    return MAX(self.owned, self.quantity);
}

- (NSString *)displayLabel {
    NSString *name = self.itemName.length > 0 ? self.itemName : self.itemId;
    return [NSString stringWithFormat:@"%@ (%ld)", name.length > 0 ? name : @"Unknown", (long)[self availableCount]];
}

@end

@implementation MiscModels

+ (NSString *)labelForStatus:(MiscFeatureStatus)status {
    switch (status) {
        case MiscFeatureStatusEnabled: return @"Enabled";
        case MiscFeatureStatusUnavailable: return @"Unavailable";
        case MiscFeatureStatusError: return @"Error";
        case MiscFeatureStatusDisabled:
        default: return @"Disabled";
    }
}

+ (NSString *)labelForDiagnosticCode:(ThrowItemDiagnosticCode)code {
    switch (code) {
        case ThrowItemDiagModuleDisabled: return @"MODULE_DISABLED";
        case ThrowItemDiagIl2CppNotReady: return @"IL2CPP_NOT_READY";
        case ThrowItemDiagClassNotResolved: return @"CLASS_NOT_RESOLVED";
        case ThrowItemDiagMethodNotResolved: return @"METHOD_NOT_RESOLVED";
        case ThrowItemDiagFieldNotResolved: return @"FIELD_NOT_RESOLVED";
        case ThrowItemDiagInvalidMatchState: return @"INVALID_MATCH_STATE";
        case ThrowItemDiagItemNotAvailable: return @"ITEM_NOT_AVAILABLE";
        case ThrowItemDiagInvalidTarget: return @"INVALID_TARGET";
        case ThrowItemDiagActionRejected: return @"ACTION_REJECTED";
        case ThrowItemDiagActionSucceeded: return @"ACTION_SUCCEEDED";
        case ThrowItemDiagUnknownFailure:
        default: return @"UNKNOWN_FAILURE";
    }
}

+ (NSString *)labelForSendStage:(ThrowItemSendStage)stage {
    switch (stage) {
        case ThrowItemStageRequestSent: return @"REQUEST_SENT";
        case ThrowItemStageServerConfirmed: return @"SERVER_CONFIRMED";
        case ThrowItemStageVisualRendered: return @"VISUAL_RENDERED";
        case ThrowItemStageRejected: return @"REJECTED";
        case ThrowItemStageIdle:
        default: return @"IDLE";
    }
}

@end
