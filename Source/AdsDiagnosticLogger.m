#import "AdsDiagnosticLogger.h"

static const NSUInteger kMaxDiagnosticEntries = 60;

@interface AdsDiagnosticLogger ()
@property (nonatomic, strong) NSMutableArray<NSString *> *entries;
@property (nonatomic, strong) dispatch_queue_t syncQueue;
@end

@implementation AdsDiagnosticLogger

+ (instancetype)sharedLogger {
    static AdsDiagnosticLogger *logger = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        logger = [[AdsDiagnosticLogger alloc] init];
    });
    return logger;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _entries = [NSMutableArray arrayWithCapacity:kMaxDiagnosticEntries];
        _syncQueue = dispatch_queue_create("com.heallios.adscontrol.logger", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (NSString *)currentTimestamp {
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        [fmt setDateFormat:@"HH:mm:ss"];
    });
    return [fmt stringFromDate:[NSDate date]];
}

- (void)logCategory:(NSString *)category message:(NSString *)message {
    __weak typeof(self) weakSelf = self;
    dispatch_async(self.syncQueue, ^{
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) return;
        NSString *line = [NSString stringWithFormat:@"[%@] [%@] %@", [strongSelf currentTimestamp], category, message];
        if (strongSelf.entries.count >= kMaxDiagnosticEntries) {
            [strongSelf.entries removeObjectAtIndex:0];
        }
        [strongSelf.entries addObject:line];
    });
}

- (NSString *)formattedLogs {
    __block NSString *result = @"";
    dispatch_sync(self.syncQueue, ^{
        if (self.entries.count == 0) {
            result = @"No diagnostic entries.";
        } else {
            result = [self.entries componentsJoinedByString:@"\n"];
        }
    });
    return result;
}

- (NSUInteger)entryCount {
    __block NSUInteger cnt = 0;
    dispatch_sync(self.syncQueue, ^{
        cnt = self.entries.count;
    });
    return cnt;
}

- (void)clearLogs {
    dispatch_async(self.syncQueue, ^{
        [self.entries removeAllObjects];
    });
}

@end
