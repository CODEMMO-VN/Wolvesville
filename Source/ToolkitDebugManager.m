#import "ToolkitDebugManager.h"
#import "AdsDiagnosticLogger.h"

static NSString *const kToolkitDebugModeEnabledKey = @"com.heallios.toolkit.debug.enabled";

@interface ToolkitDebugManager ()
@property (nonatomic, strong, readwrite) ToolkitDebugLogger *logger;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *moduleHealthMap;
@property (nonatomic, strong) dispatch_queue_t stateQueue;
@end

@implementation ToolkitDebugManager

+ (instancetype)sharedManager {
    static ToolkitDebugManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ToolkitDebugManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _logger = [[ToolkitDebugLogger alloc] initWithMaxEvents:250];
        _stateQueue = dispatch_queue_create("com.heallios.toolkit.debugmanager", DISPATCH_QUEUE_SERIAL);
        _moduleHealthMap = [NSMutableDictionary dictionary];
        for (NSString *mod in [self trackedModuleOrder]) {
            _moduleHealthMap[mod] = @{
                @"state": @"IDLE",
                @"code": @"NOT_CHECKED",
                @"detail": @"Awaiting first diagnostic sample"
            };
        }
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        if ([defaults objectForKey:kToolkitDebugModeEnabledKey] == nil) {
            [defaults setBool:YES forKey:kToolkitDebugModeEnabledKey];
        }
        _debugEnabled = [defaults boolForKey:kToolkitDebugModeEnabledKey];
    }
    return self;
}

- (NSArray<NSString *> *)trackedModuleOrder {
    return @[
        @"Runtime Bridge",
        @"Multi-Channel Chat",
        @"Show All Player Roles",
        @"Spam Throw Item",
        @"Ads Control"
    ];
}

- (void)setDebugEnabled:(BOOL)debugEnabled {
    _debugEnabled = debugEnabled;
    [[NSUserDefaults standardUserDefaults] setBool:debugEnabled forKey:kToolkitDebugModeEnabledKey];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"DEBUG"
                                            message:debugEnabled ? @"Toolkit Debug Mode = ON" : @"Toolkit Debug Mode = OFF"];
    [self notifyUI];
}

- (void)notifyUI {
    void (^cb)(void) = self.onDebugStateUpdated;
    if (!cb) return;
    if ([NSThread isMainThread]) {
        cb();
    } else {
        __weak typeof(self) weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (strongSelf && strongSelf.onDebugStateUpdated) {
                strongSelf.onDebugStateUpdated();
            }
        });
    }
}

- (void)recordModule:(NSString *)moduleName
           component:(NSString *)componentName
              method:(NSString *)methodName
            category:(NSString *)category
                code:(NSString *)diagnosticCode
            severity:(ToolkitDiagnosticSeverity)severity
        runtimeState:(NSString *)runtimeState
          matchState:(nullable NSString *)matchState
              result:(NSString *)executionResult
        errorDetails:(nullable NSString *)errorDetails {
    if (!self.debugEnabled && severity != ToolkitDiagnosticSeverityError) {
        // Always update module health even when verbose debug is OFF, skip non-error event churn
        [self setHealthForModule:moduleName state:executionResult code:diagnosticCode detail:errorDetails ?: executionResult];
        return;
    }

    ToolkitDiagnosticEvent *evt = [[ToolkitDiagnosticEvent alloc] initWithSessionId:self.logger.sessionId
                                                                         moduleName:moduleName
                                                                      componentName:componentName
                                                                         methodName:methodName
                                                                      eventCategory:category
                                                                     diagnosticCode:diagnosticCode
                                                                           severity:severity
                                                                       runtimeState:runtimeState
                                                                         matchState:matchState
                                                                    executionResult:executionResult
                                                                       errorDetails:errorDetails];
    [self.logger appendEvent:evt];

    NSString *healthState = (severity == ToolkitDiagnosticSeverityError) ? @"ERROR" : ((severity == ToolkitDiagnosticSeverityWarning) ? @"WARN" : @"OK");
    [self setHealthForModule:moduleName state:healthState code:diagnosticCode detail:(errorDetails.length > 0 ? errorDetails : executionResult)];

    if (severity == ToolkitDiagnosticSeverityError) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"DEBUG_ERR" message:[evt formattedShortLine]];
    }
    [self notifyUI];
}

- (void)recordRuntimeBridgeStage:(NSString *)stageName
                           class:(nullable NSString *)className
                          method:(nullable NSString *)methodName
               expectedSignature:(nullable NSString *)expectedSig
                 actualSignature:(nullable NSString *)actualSig
                            code:(NSString *)diagnosticCode
                        severity:(ToolkitDiagnosticSeverity)severity
                    runtimeState:(NSString *)runtimeState
                          result:(NSString *)result {
    NSString *detail = nil;
    if (severity == ToolkitDiagnosticSeverityError || severity == ToolkitDiagnosticSeverityWarning) {
        detail = [NSString stringWithFormat:@"stage=%@ class=%@ method=%@ exp=%@ act=%@",
                  stageName ?: @"-",
                  className ?: @"-",
                  methodName ?: @"-",
                  expectedSig ?: @"-",
                  actualSig ?: @"-"];
    }
    [self recordModule:@"Runtime Bridge"
             component:className ?: @"Il2CppRuntimeBridge"
                method:methodName ?: stageName
              category:@"BRIDGE_TRACE"
                  code:diagnosticCode
              severity:severity
          runtimeState:runtimeState
            matchState:nil
                result:result
          errorDetails:detail];
}

- (void)setHealthForModule:(NSString *)moduleName
                     state:(NSString *)healthState
                      code:(NSString *)diagnosticCode
                    detail:(nullable NSString *)detail {
    if (moduleName.length == 0) return;
    NSString *st = healthState.length > 0 ? [healthState copy] : @"IDLE";
    NSString *cd = diagnosticCode.length > 0 ? [diagnosticCode copy] : @"UNSPECIFIED";
    NSString *dt = detail.length > 0 ? [detail copy] : @"";
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.stateQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        strongSelf.moduleHealthMap[moduleName] = @{
            @"state": st,
            @"code": cd,
            @"detail": dt
        };
    });
}

- (NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *)allModuleHealth {
    __block NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *out = @{};
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.stateQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        out = [strongSelf.moduleHealthMap copy];
    });
    return out;
}

- (void)updateLifecycleState:(NSString *)state {
    [self.logger updateLifecycleState:state];
}

- (void)handleAppDidEnterBackground {
    [self.logger updateLifecycleState:@"Background"];
    [self.logger flushToDiskAsync];
}

- (void)clearDebugSession {
    [self.logger clearSession];
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.stateQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        for (NSString *mod in [strongSelf trackedModuleOrder]) {
            strongSelf.moduleHealthMap[mod] = @{
                @"state": @"IDLE",
                @"code": @"CLEARED",
                @"detail": @"Debug session cleared"
            };
        }
    });
    [self notifyUI];
}

@end
