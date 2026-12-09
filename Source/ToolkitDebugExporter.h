#import <Foundation/Foundation.h>
#import "ToolkitDebugManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface ToolkitDebugExporter : NSObject

+ (NSDictionary<NSString *, NSData *> *)buildReportFilesForManager:(ToolkitDebugManager *)manager;
+ (nullable NSData *)createZipArchiveWithFiles:(NSDictionary<NSString *, NSData *> *)files;
+ (nullable NSURL *)exportDiagnosticZipForManager:(ToolkitDebugManager *)manager error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
