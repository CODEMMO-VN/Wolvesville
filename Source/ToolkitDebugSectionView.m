#import "ToolkitDebugSectionView.h"
#import "ToolkitDebugManager.h"
#import "ToolkitDebugExporter.h"
#import "AdsOverlayTheme.h"

@interface ToolkitDebugSectionView ()
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) NSMutableArray<UILabel *> *secondaryLabels;
@property (nonatomic, strong) UISwitch *debugModeSwitch;
@property (nonatomic, strong) UILabel *bridgeStatusLabel;
@property (nonatomic, strong) UILabel *countersLabel;
@property (nonatomic, strong) UILabel *lastFailureLabel;
@property (nonatomic, strong) UITextView *moduleHealthTextView;
@property (nonatomic, strong) UITextView *recentEventsTextView;
@property (nonatomic, strong) UIButton *exportButton;
@property (nonatomic, strong) UIButton *clearButton;
@end

@implementation ToolkitDebugSectionView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _primaryLabels = [NSMutableArray array];
        _secondaryLabels = [NSMutableArray array];
        [self buildUIWithCardWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];

        __weak typeof(self) weakSelf = self;
        [ToolkitDebugManager sharedManager].onDebugStateUpdated = ^{
            [weakSelf render];
        };
    }
    return self;
}

- (void)dealloc {
    [ToolkitDebugManager sharedManager].onDebugStateUpdated = nil;
}

- (void)buildUIWithCardWidth:(CGFloat)cardW {
    self.cardView = [[UIView alloc] initWithFrame:self.bounds];
    self.cardView.layer.cornerRadius = 10.0;
    self.cardView.layer.borderWidth = 1.0;
    [self addSubview:self.cardView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 84.0, 20.0)];
    title.text = @"DEBUG & DIAGNOSTICS";
    title.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    [self.primaryLabels addObject:title];
    [self.cardView addSubview:title];

    self.debugModeSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.debugModeSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.debugModeSwitch.center = CGPointMake(cardW - 34.0, 20.0);
    [self.debugModeSwitch addTarget:self action:@selector(handleDebugSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.debugModeSwitch];

    self.bridgeStatusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 34.0, cardW - 24.0, 16.0)];
    self.bridgeStatusLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightSemibold];
    [self.primaryLabels addObject:self.bridgeStatusLabel];
    [self.cardView addSubview:self.bridgeStatusLabel];

    self.countersLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 52.0, cardW - 24.0, 16.0)];
    self.countersLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightRegular];
    [self.secondaryLabels addObject:self.countersLabel];
    [self.cardView addSubview:self.countersLabel];

    self.lastFailureLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 68.0, cardW - 24.0, 24.0)];
    self.lastFailureLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.lastFailureLabel.numberOfLines = 2;
    [self.secondaryLabels addObject:self.lastFailureLabel];
    [self.cardView addSubview:self.lastFailureLabel];

    self.moduleHealthTextView = [[UITextView alloc] initWithFrame:CGRectMake(12.0, 96.0, cardW - 24.0, 60.0)];
    self.moduleHealthTextView.editable = NO;
    self.moduleHealthTextView.font = [UIFont monospacedSystemFontOfSize:9.0 weight:UIFontWeightRegular];
    self.moduleHealthTextView.layer.cornerRadius = 6.0;
    self.moduleHealthTextView.layer.borderWidth = 0.8;
    self.moduleHealthTextView.textContainerInset = UIEdgeInsetsMake(4.0, 4.0, 4.0, 4.0);
    [self.cardView addSubview:self.moduleHealthTextView];

    self.recentEventsTextView = [[UITextView alloc] initWithFrame:CGRectMake(12.0, 160.0, cardW - 24.0, 52.0)];
    self.recentEventsTextView.editable = NO;
    self.recentEventsTextView.font = [UIFont monospacedSystemFontOfSize:8.5 weight:UIFontWeightRegular];
    self.recentEventsTextView.layer.cornerRadius = 6.0;
    self.recentEventsTextView.layer.borderWidth = 0.8;
    self.recentEventsTextView.textContainerInset = UIEdgeInsetsMake(4.0, 4.0, 4.0, 4.0);
    [self.cardView addSubview:self.recentEventsTextView];

    CGFloat btnW = (cardW - 30.0) * 0.5;
    self.exportButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.exportButton.frame = CGRectMake(12.0, 216.0, btnW, 26.0);
    [self.exportButton setTitle:@"Export ZIP" forState:UIControlStateNormal];
    self.exportButton.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    self.exportButton.layer.cornerRadius = 6.0;
    self.exportButton.layer.borderWidth = 0.8;
    [self.exportButton addTarget:self action:@selector(handleExportTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.exportButton];

    self.clearButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.clearButton.frame = CGRectMake(18.0 + btnW, 216.0, btnW, 26.0);
    [self.clearButton setTitle:@"Clear Debug" forState:UIControlStateNormal];
    self.clearButton.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    self.clearButton.layer.cornerRadius = 6.0;
    self.clearButton.layer.borderWidth = 0.8;
    [self.clearButton addTarget:self action:@selector(handleClearTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.clearButton];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    for (UILabel *lbl in self.primaryLabels) {
        lbl.textColor = [AdsOverlayTheme textPrimaryColor];
    }
    for (UILabel *lbl in self.secondaryLabels) {
        lbl.textColor = [AdsOverlayTheme textSecondaryColor];
    }
    self.debugModeSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.debugModeSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];

    for (UITextView *tv in @[self.moduleHealthTextView, self.recentEventsTextView]) {
        tv.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
        tv.textColor = [AdsOverlayTheme textPrimaryColor];
        tv.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    }
    for (UIButton *btn in @[self.exportButton, self.clearButton]) {
        btn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        btn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }
}

- (void)render {
    ToolkitDebugManager *mgr = [ToolkitDebugManager sharedManager];
    ToolkitDebugLogger *logger = mgr.logger;
    self.debugModeSwitch.on = mgr.debugEnabled;
    self.bridgeStatusLabel.text = [NSString stringWithFormat:@"Runtime Bridge: %@ (Session %@)",
                                   logger.lastRuntimeState ?: @"NOT_INITIALIZED",
                                   logger.sessionId ?: @"-"];
    self.countersLabel.text = [NSString stringWithFormat:@"Errors: %lu | Warnings: %lu | Events: %lu",
                               (unsigned long)logger.errorCount,
                               (unsigned long)logger.warningCount,
                               (unsigned long)[logger allEvents].count];
    self.lastFailureLabel.text = [NSString stringWithFormat:@"Last Failure: %@",
                                  logger.lastFailureSummary ?: @"None"];

    NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *health = [mgr allModuleHealth];
    NSMutableString *healthStr = [NSMutableString string];
    for (NSString *mod in [mgr trackedModuleOrder]) {
        NSDictionary *info = health[mod];
        [healthStr appendFormat:@"%@: %@ [%@]\n",
         mod,
         info[@"state"] ?: @"IDLE",
         info[@"code"] ?: @"NOT_CHECKED"];
    }
    self.moduleHealthTextView.text = healthStr;

    NSArray<ToolkitDiagnosticEvent *> *recent = [logger recentEventsWithLimit:6];
    NSMutableString *evtStr = [NSMutableString string];
    for (ToolkitDiagnosticEvent *e in recent) {
        [evtStr appendFormat:@"%@\n", [e formattedShortLine]];
    }
    self.recentEventsTextView.text = (evtStr.length > 0) ? evtStr : @"No recent diagnostic events.";
}

- (void)handleDebugSwitchChanged:(UISwitch *)sender {
    [ToolkitDebugManager sharedManager].debugEnabled = sender.isOn;
    [self render];
}

- (void)handleExportTapped {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *err = nil;
        NSURL *zipURL = [ToolkitDebugExporter exportDiagnosticZipForManager:[ToolkitDebugManager sharedManager] error:&err];
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) strongSelf = weakSelf;
            if (!strongSelf) return;
            if (!zipURL || err) {
                [[ToolkitDebugManager sharedManager] recordModule:@"Core"
                                                        component:@"ToolkitDebugExporter"
                                                           method:@"exportDiagnosticZipForManager:"
                                                         category:@"EXPORT"
                                                             code:@"EXPORT_FAILED"
                                                         severity:ToolkitDiagnosticSeverityError
                                                     runtimeState:[ToolkitDebugManager sharedManager].logger.lastRuntimeState
                                                       matchState:nil
                                                           result:@"FAILED"
                                                     errorDetails:err.localizedDescription ?: @"ZIP write failed"];
                [strongSelf render];
                return;
            }
            [[ToolkitDebugManager sharedManager] recordModule:@"Core"
                                                    component:@"ToolkitDebugExporter"
                                                       method:@"exportDiagnosticZipForManager:"
                                                     category:@"EXPORT"
                                                         code:@"EXPORT_ZIP_READY"
                                                     severity:ToolkitDiagnosticSeverityInfo
                                                 runtimeState:[ToolkitDebugManager sharedManager].logger.lastRuntimeState
                                                   matchState:nil
                                                       result:@"OK"
                                                 errorDetails:zipURL.lastPathComponent];
            UIViewController *presenter = strongSelf.window.rootViewController;
            while (presenter.presentedViewController) {
                presenter = presenter.presentedViewController;
            }
            if (presenter) {
                UIActivityViewController *avc = [[UIActivityViewController alloc] initWithActivityItems:@[zipURL] applicationActivities:nil];
                if (avc.popoverPresentationController) {
                    avc.popoverPresentationController.sourceView = strongSelf.exportButton;
                    avc.popoverPresentationController.sourceRect = strongSelf.exportButton.bounds;
                }
                [presenter presentViewController:avc animated:YES completion:nil];
            }
            [strongSelf render];
        });
    });
}

- (void)handleClearTapped {
    [[ToolkitDebugManager sharedManager] clearDebugSession];
    [self render];
}

@end
