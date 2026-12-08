#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HiddenRolesLogger : NSObject

- (void)logEvent:(NSString *)message;
- (void)logError:(NSString *)message;

@end

NS_ASSUME_NONNULL_END
