#import "ToolkitDiagnosticEvent.h"

@implementation ToolkitDiagnosticEvent

+ (NSString *)labelForSeverity:(ToolkitDiagnosticSeverity)severity {
    switch (severity) {
        case ToolkitDiagnosticSeverityError: return @"ERROR";
        case ToolkitDiagnosticSeverityWarning: return @"WARN";
        case ToolkitDiagnosticSeverityInfo:
        default: return @"INFO";
    }
}

+ (NSString *)currentISOTimestamp {
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        fmt = [[NSDateFormatter alloc] init];
        fmt.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
        fmt.timeZone = [NSTimeZone timeZoneWithAbbreviation:@"UTC"];
        [fmt setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"];
    });
    return [fmt stringFromDate:[NSDate date]];
}

+ (NSString *)sanitizeText:(nullable NSString *)raw maxLen:(NSUInteger)maxLen {
    if (![raw isKindOfClass:[NSString class]] || raw.length == 0) return @"";
    NSString *cleaned = [[raw stringByReplacingOccurrencesOfString:@"\r" withString:@" "]
                         stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
    if (cleaned.length > maxLen) {
        return [cleaned substringToIndex:maxLen];
    }
    return cleaned;
}

- (instancetype)initWithSessionId:(NSString *)sessionId
                       moduleName:(NSString *)moduleName
                    componentName:(NSString *)componentName
                       methodName:(NSString *)methodName
                    eventCategory:(NSString *)eventCategory
                   diagnosticCode:(NSString *)diagnosticCode
                         severity:(ToolkitDiagnosticSeverity)severity
                     runtimeState:(NSString *)runtimeState
                       matchState:(nullable NSString *)matchState
                  executionResult:(NSString *)executionResult
                     errorDetails:(nullable NSString *)errorDetails {
    self = [super init];
    if (self) {
        _timestamp = [[self class] currentISOTimestamp];
        _sessionId = [[self class] sanitizeText:(sessionId.length > 0 ? sessionId : @"unknown") maxLen:48];
        _moduleName = [[self class] sanitizeText:(moduleName.length > 0 ? moduleName : @"Core") maxLen:48];
        _componentName = [[self class] sanitizeText:(componentName.length > 0 ? componentName : @"Unknown") maxLen:64];
        _methodName = [[self class] sanitizeText:(methodName.length > 0 ? methodName : @"-") maxLen:80];
        _eventCategory = [[self class] sanitizeText:(eventCategory.length > 0 ? eventCategory : @"DIAG") maxLen:32];
        _diagnosticCode = [[self class] sanitizeText:(diagnosticCode.length > 0 ? diagnosticCode : @"UNSPECIFIED") maxLen:64];
        _severity = severity;
        _runtimeState = [[self class] sanitizeText:(runtimeState.length > 0 ? runtimeState : @"UNKNOWN") maxLen:48];
        _matchState = [[self class] sanitizeText:(matchState.length > 0 ? matchState : @"Lobby") maxLen:48];
        _executionResult = [[self class] sanitizeText:(executionResult.length > 0 ? executionResult : @"OK") maxLen:64];
        _errorDetails = [[self class] sanitizeText:errorDetails maxLen:220];
    }
    return self;
}

- (NSDictionary<NSString *, id> *)toDictionary {
    return @{
        @"timestamp": self.timestamp,
        @"sessionId": self.sessionId,
        @"module": self.moduleName,
        @"component": self.componentName,
        @"method": self.methodName,
        @"category": self.eventCategory,
        @"diagnosticCode": self.diagnosticCode,
        @"severity": [[self class] labelForSeverity:self.severity],
        @"runtimeState": self.runtimeState,
        @"matchState": self.matchState,
        @"executionResult": self.executionResult,
        @"errorDetails": self.errorDetails
    };
}

- (NSString *)toJSONLine {
    NSError *err = nil;
    NSData *data = [NSJSONSerialization dataWithJSONObject:[self toDictionary] options:0 error:&err];
    if (!data || err) {
        return @"{\"diagnosticCode\":\"SERIALIZE_ERROR\"}";
    }
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"{}";
}

- (NSString *)formattedShortLine {
    NSString *shortTime = (self.timestamp.length >= 19) ? [self.timestamp substringWithRange:NSMakeRange(11, 8)] : self.timestamp;
    NSString *sev = [[self class] labelForSeverity:self.severity];
    if (self.errorDetails.length > 0) {
        return [NSString stringWithFormat:@"[%@] [%@] [%@] %@ -> %@",
                shortTime, sev, self.moduleName, self.diagnosticCode, self.errorDetails];
    }
    return [NSString stringWithFormat:@"[%@] [%@] [%@] %@ (%@)",
            shortTime, sev, self.moduleName, self.diagnosticCode, self.executionResult];
}

@end
