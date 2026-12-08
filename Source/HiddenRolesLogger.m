#import "HiddenRolesLogger.h"
#import "AdsDiagnosticLogger.h"

@implementation HiddenRolesLogger

- (void)logEvent:(NSString *)message {
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"TEST" message:message];
}

- (void)logError:(NSString *)message {
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"TEST_ERR" message:message];
}

@end
