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

@interface MiscModels : NSObject

+ (NSString *)labelForStatus:(MiscFeatureStatus)status;
+ (NSString *)labelForDiagnosticCode:(ThrowItemDiagnosticCode)code;

@end

NS_ASSUME_NONNULL_END
