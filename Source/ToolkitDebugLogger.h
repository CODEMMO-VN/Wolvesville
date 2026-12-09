#import <Foundation/Foundation.h>
#import "ToolkitDiagnosticEvent.h"

NS_ASSUME_NONNULL_BEGIN

@interface ToolkitDebugLogger : NSObject

@property (nonatomic, copy, readonly) NSString *sessionId;
@property (nonatomic, assign, readonly) NSUInteger maxEvents;
@property (nonatomic, assign, readonly) NSUInteger errorCount;
@property (nonatomic, assign, readonly) NSUInteger warningCount;
@property (nonatomic, copy, readonly, nullable) NSString *lastFailureSummary;
@property (nonatomic, copy, readonly) NSString *lastKnownModule;
@property (nonatomic, copy, readonly) NSString *lastRuntimeState;
@property (nonatomic, copy, readonly) NSString *lifecycleState;

- (instancetype)initWithMaxEvents:(NSUInteger)maxEvents;
- (void)appendEvent:(ToolkitDiagnosticEvent *)event;
- (void)updateLifecycleState:(NSString *)state;
- (NSArray<ToolkitDiagnosticEvent *> *)recentEventsWithLimit:(NSUInteger)limit;
- (NSArray<ToolkitDiagnosticEvent *> *)allEvents;
- (NSDictionary<NSString *, NSNumber *> *)errorCountsByCode;
- (NSDictionary<NSString *, id> *)crashContextSnapshot;
- (void)flushToDiskAsync;
- (void)clearSession;

@end

NS_ASSUME_NONNULL_END
