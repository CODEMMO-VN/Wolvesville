#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AdsDiagnosticLogger : NSObject

+ (instancetype)sharedLogger;
- (void)logCategory:(NSString *)category message:(NSString *)message;
- (NSString *)formattedLogs;
- (NSUInteger)entryCount;
- (void)clearLogs;

@end

NS_ASSUME_NONNULL_END
