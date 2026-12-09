#import "ToolkitDebugLogger.h"

static const NSUInteger kDefaultMaxDebugEvents = 250;
static const NSUInteger kMaxLogFileBytes = 256 * 1024;

@interface ToolkitDebugLogger ()
@property (nonatomic, copy, readwrite) NSString *sessionId;
@property (nonatomic, assign, readwrite) NSUInteger maxEvents;
@property (nonatomic, assign, readwrite) NSUInteger errorCount;
@property (nonatomic, assign, readwrite) NSUInteger warningCount;
@property (nonatomic, copy, readwrite, nullable) NSString *lastFailureSummary;
@property (nonatomic, copy, readwrite) NSString *lastKnownModule;
@property (nonatomic, copy, readwrite) NSString *lastRuntimeState;
@property (nonatomic, copy, readwrite) NSString *lifecycleState;
@property (nonatomic, strong) NSMutableArray<ToolkitDiagnosticEvent *> *ringBuffer;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *errorCodeHistogram;
@property (nonatomic, strong) dispatch_queue_t logQueue;
@property (nonatomic, assign) NSTimeInterval lastFlushMonotonic;
@end

@implementation ToolkitDebugLogger

- (instancetype)init {
    return [self initWithMaxEvents:kDefaultMaxDebugEvents];
}

- (instancetype)initWithMaxEvents:(NSUInteger)maxEvents {
    self = [super init];
    if (self) {
        _maxEvents = (maxEvents >= 20 && maxEvents <= 1000) ? maxEvents : kDefaultMaxDebugEvents;
        _sessionId = [[[NSUUID UUID] UUIDString] substringToIndex:8];
        _ringBuffer = [NSMutableArray arrayWithCapacity:_maxEvents];
        _errorCodeHistogram = [NSMutableDictionary dictionary];
        _logQueue = dispatch_queue_create("com.heallios.toolkit.debuglogger", DISPATCH_QUEUE_SERIAL);
        _lastKnownModule = @"Core";
        _lastRuntimeState = @"NOT_INITIALIZED";
        _lifecycleState = @"Foreground";
        _lastFlushMonotonic = 0;
    }
    return self;
}

- (void)appendEvent:(ToolkitDiagnosticEvent *)event {
    if (!event) return;
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;

        if (strongSelf.ringBuffer.count >= strongSelf.maxEvents) {
            [strongSelf.ringBuffer removeObjectAtIndex:0];
        }
        [strongSelf.ringBuffer addObject:event];
        strongSelf.lastKnownModule = event.moduleName;
        strongSelf.lastRuntimeState = event.runtimeState;

        if (event.severity == ToolkitDiagnosticSeverityError) {
            strongSelf.errorCount++;
            strongSelf.lastFailureSummary = [NSString stringWithFormat:@"[%@] %@ (%@)",
                                             event.moduleName, event.diagnosticCode, event.errorDetails.length > 0 ? event.errorDetails : event.executionResult];
            NSUInteger prev = [strongSelf.errorCodeHistogram[event.diagnosticCode] unsignedIntegerValue];
            strongSelf.errorCodeHistogram[event.diagnosticCode] = @(prev + 1);
        } else if (event.severity == ToolkitDiagnosticSeverityWarning) {
            strongSelf.warningCount++;
        }

        NSTimeInterval now = [[NSProcessInfo processInfo] systemUptime];
        if (event.severity == ToolkitDiagnosticSeverityError || (now - strongSelf.lastFlushMonotonic) >= 10.0) {
            strongSelf.lastFlushMonotonic = now;
            [strongSelf writeRingBufferToDiskUnlocked];
        }
    });
}

- (void)updateLifecycleState:(NSString *)state {
    NSString *next = (state.length > 0) ? [state copy] : @"Unknown";
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        strongSelf.lifecycleState = next;
    });
}

- (NSArray<ToolkitDiagnosticEvent *> *)recentEventsWithLimit:(NSUInteger)limit {
    __block NSArray<ToolkitDiagnosticEvent *> *out = @[];
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        NSUInteger count = strongSelf.ringBuffer.count;
        if (count == 0) return;
        NSUInteger take = (limit == 0 || limit >= count) ? count : limit;
        out = [[strongSelf.ringBuffer subarrayWithRange:NSMakeRange(count - take, take)] copy];
    });
    return out;
}

- (NSArray<ToolkitDiagnosticEvent *> *)allEvents {
    return [self recentEventsWithLimit:0];
}

- (NSDictionary<NSString *, NSNumber *> *)errorCountsByCode {
    __block NSDictionary<NSString *, NSNumber *> *out = @{};
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        out = [strongSelf.errorCodeHistogram copy];
    });
    return out;
}

- (NSDictionary<NSString *, id> *)crashContextSnapshot {
    __block NSDictionary<NSString *, id> *snap = @{};
    BOOL onMain = [NSThread isMainThread];
    __weak typeof(self) weakSelf = self;
    dispatch_sync(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        ToolkitDiagnosticEvent *lastEvt = strongSelf.ringBuffer.lastObject;
        NSString *gameVer = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"5.40.1196";
        snap = @{
            @"sessionId": strongSelf.sessionId ?: @"",
            @"lastKnownModule": strongSelf.lastKnownModule ?: @"Core",
            @"lastDiagnosticEvent": lastEvt ? [lastEvt toDictionary] : @{},
            @"runtimeState": strongSelf.lastRuntimeState ?: @"NOT_INITIALIZED",
            @"lifecycleState": strongSelf.lifecycleState ?: @"Unknown",
            @"mainThreadCaller": @(onMain),
            @"errorCount": @(strongSelf.errorCount),
            @"warningCount": @(strongSelf.warningCount),
            @"buildVersion": @"WolvesvilleToolkit 1.0.0 (ARM64)",
            @"gameVersion": gameVer,
            @"unityFrameworkUUID": @"C7D3AED6-EC35-31EC-B0A9-D8678A884E79"
        };
    });
    return snap;
}

- (NSString *)logFilePath {
    NSArray<NSString *> *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *base = docs.firstObject ?: NSTemporaryDirectory();
    NSString *dir = [base stringByAppendingPathComponent:@"WolvesvilleToolkitDebug"];
    return [dir stringByAppendingPathComponent:@"latest_session.jsonl"];
}

- (void)writeRingBufferToDiskUnlocked {
    NSString *path = [self logFilePath];
    NSString *dir = [path stringByDeletingLastPathComponent];
    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:dir]) {
        [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    NSMutableString *buf = [NSMutableString string];
    for (ToolkitDiagnosticEvent *evt in self.ringBuffer) {
        [buf appendString:[evt toJSONLine]];
        [buf appendString:@"\n"];
    }
    NSData *data = [buf dataUsingEncoding:NSUTF8StringEncoding];
    if (data.length > kMaxLogFileBytes) {
        NSUInteger trimStart = data.length - kMaxLogFileBytes;
        data = [data subdataWithRange:NSMakeRange(trimStart, kMaxLogFileBytes)];
    }
    [data writeToFile:path atomically:YES];
}

- (void)flushToDiskAsync {
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        [strongSelf writeRingBufferToDiskUnlocked];
    });
}

- (void)clearSession {
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.logQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        [strongSelf.ringBuffer removeAllObjects];
        [strongSelf.errorCodeHistogram removeAllObjects];
        strongSelf.errorCount = 0;
        strongSelf.warningCount = 0;
        strongSelf.lastFailureSummary = nil;
        strongSelf.sessionId = [[[NSUUID UUID] UUIDString] substringToIndex:8];
        [[NSFileManager defaultManager] removeItemAtPath:[strongSelf logFilePath] error:nil];
    });
}

@end
