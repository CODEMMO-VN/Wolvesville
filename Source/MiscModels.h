#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, MiscFeatureStatus) {
    MiscFeatureStatusDisabled = 0,
    MiscFeatureStatusEnabled,
    MiscFeatureStatusUnavailable,
    MiscFeatureStatusError
};

@interface MiscModels : NSObject

+ (NSString *)labelForStatus:(MiscFeatureStatus)status;

@end

NS_ASSUME_NONNULL_END
