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

@end
