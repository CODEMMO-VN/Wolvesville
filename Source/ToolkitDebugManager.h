#import <Foundation/Foundation.h>
#import "ToolkitDiagnosticEvent.h"
#import "ToolkitDebugLogger.h"

NS_ASSUME_NONNULL_BEGIN

@interface ToolkitDebugManager : NSObject

@property (nonatomic, strong, readonly) ToolkitDebugLogger *logger;
@property (nonatomic, assign) BOOL debugEnabled;
@property (nonatomic, copy, nullable) void (^onDebugStateUpdated)(void);

+ (instancetype)sharedManager;

- (void)recordModule:(NSString *)moduleName
           component:(NSString *)componentName
              method:(NSString *)methodName
            category:(NSString *)category
                code:(NSString *)diagnosticCode
            severity:(ToolkitDiagnosticSeverity)severity
        runtimeState:(NSString *)runtimeState
          matchState:(nullable NSString *)matchState
              result:(NSString *)executionResult
        errorDetails:(nullable NSString *)errorDetails;

- (void)recordRuntimeBridgeStage:(NSString *)stageName
                           class:(nullable NSString *)className
                          method:(nullable NSString *)methodName
               expectedSignature:(nullable NSString *)expectedSig
                 actualSignature:(nullable NSString *)actualSig
                            code:(NSString *)diagnosticCode
                        severity:(ToolkitDiagnosticSeverity)severity
                    runtimeState:(NSString *)runtimeState
                          result:(NSString *)result;

- (void)setHealthForModule:(NSString *)moduleName
                     state:(NSString *)healthState
                      code:(NSString *)diagnosticCode
                    detail:(nullable NSString *)detail;

- (NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *)allModuleHealth;
- (NSArray<NSString *> *)trackedModuleOrder;
- (void)updateLifecycleState:(NSString *)state;
- (void)handleAppDidEnterBackground;
- (void)clearDebugSession;

@end

NS_ASSUME_NONNULL_END
