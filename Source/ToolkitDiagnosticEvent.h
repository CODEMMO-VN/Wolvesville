#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, ToolkitDiagnosticSeverity) {
    ToolkitDiagnosticSeverityInfo = 0,
    ToolkitDiagnosticSeverityWarning,
    ToolkitDiagnosticSeverityError
};

@interface ToolkitDiagnosticEvent : NSObject

@property (nonatomic, copy, readonly) NSString *timestamp;
@property (nonatomic, copy, readonly) NSString *sessionId;
@property (nonatomic, copy, readonly) NSString *moduleName;
@property (nonatomic, copy, readonly) NSString *componentName;
@property (nonatomic, copy, readonly) NSString *methodName;
@property (nonatomic, copy, readonly) NSString *eventCategory;
@property (nonatomic, copy, readonly) NSString *diagnosticCode;
@property (nonatomic, assign, readonly) ToolkitDiagnosticSeverity severity;
@property (nonatomic, copy, readonly) NSString *runtimeState;
@property (nonatomic, copy, readonly) NSString *matchState;
@property (nonatomic, copy, readonly) NSString *executionResult;
@property (nonatomic, copy, readonly) NSString *errorDetails;

+ (NSString *)labelForSeverity:(ToolkitDiagnosticSeverity)severity;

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
                     errorDetails:(nullable NSString *)errorDetails;

- (NSDictionary<NSString *, id> *)toDictionary;
- (NSString *)toJSONLine;
- (NSString *)formattedShortLine;

@end

NS_ASSUME_NONNULL_END
