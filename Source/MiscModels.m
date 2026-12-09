#import "MiscModels.h"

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

@end
