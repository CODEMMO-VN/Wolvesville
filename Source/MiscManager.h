#import <Foundation/Foundation.h>
#import "MiscModels.h"
#import "MiscSettings.h"
#import "MiscThrowItemController.h"

NS_ASSUME_NONNULL_BEGIN

@interface MiscManager : NSObject

@property (nonatomic, strong, readonly) MiscSettings *settings;
@property (nonatomic, strong, readonly) MiscThrowItemController *throwItemController;
@property (nonatomic, copy, readonly) NSString *curtainStatusDetail;

- (void)setThrowTargetSeatIndex:(NSInteger)seatIdxTo;
- (void)setSpamThrowEnabled:(BOOL)enabled;
- (void)setSelectedThrowItemId:(NSString *)itemId;
- (void)setSpamIntervalSeconds:(NSTimeInterval)intervalSeconds;
- (void)resetSpamIntervalDefault;
- (NSArray<ThrowItemCatalogEntry *> *)refreshAvailableThrowItems;
- (NSString *)selectedItemSummaryText;
- (void)setRemoveFirstNightCurtainEnabled:(BOOL)enabled;
- (BOOL)applyFirstNightCurtainRemovalIfNeeded;
- (void)stopCurtainWatcherForReason:(NSString *)reason;
- (ThrowItemDiagnosticCode)runThrowDiagnosticAndExecute:(BOOL)execute;
- (void)stopActiveTestsForReason:(NSString *)reason;
- (NSString *)summaryStatusText;

@end

NS_ASSUME_NONNULL_END
