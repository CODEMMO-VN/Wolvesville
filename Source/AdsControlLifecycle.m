#import "AdsControlLifecycle.h"
#import "AdsFloatingLauncher.h"
#import "AdsFloatingDragHandler.h"
#import "AdsFloatingPositionStore.h"
#import "AdsControlPanel.h"
#import "AdsEntitlementService.h"
#import "AdsStatusPresenter.h"
#import "AdsDiagnosticLogger.h"
#import "HiddenRolesManager.h"
#import "MiscTestController.h"

@interface AdsControlOverlayContainerView : UIView
@property (nonatomic, copy, nullable) void (^onLayoutUpdated)(void);
@end

@implementation AdsControlOverlayContainerView
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    return (hit == self) ? nil : hit;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.onLayoutUpdated) self.onLayoutUpdated();
}

- (void)safeAreaInsetsDidChange {
    [super safeAreaInsetsDidChange];
    if (self.onLayoutUpdated) self.onLayoutUpdated();
}
@end

@interface AdsControlLifecycle ()
@property (nonatomic, assign) BOOL started;
@property (nonatomic, strong) AdsControlOverlayContainerView *overlayRoot;
@property (nonatomic, strong) AdsFloatingLauncher *launcher;
@property (nonatomic, strong) AdsFloatingDragHandler *dragHandler;
@property (nonatomic, strong) AdsFloatingPositionStore *positionStore;
@property (nonatomic, strong) AdsControlSettings *settings;
@property (nonatomic, strong) AdsEntitlementService *entitlementService;
@property (nonatomic, strong) AdsStatusPresenter *statusPresenter;
@property (nonatomic, strong) HiddenRolesManager *hiddenRolesManager;
@property (nonatomic, strong) MiscTestController *miscController;
@property (nonatomic, strong, nullable) AdsControlPanel *activePanel;
- (void)ensureOverlayAttached;
- (void)togglePanel;
- (void)closePanel;
- (void)renderActivePanel;
- (void)refreshEntitlement;
@end

@implementation AdsControlLifecycle

+ (instancetype)sharedInstance {
    static AdsControlLifecycle *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[AdsControlLifecycle alloc] init];
    });
    return instance;
}

- (void)startIfTargetApplication {
    if (self.started) return;
    NSString *bundlePath = [[NSBundle mainBundle] bundlePath];
    if ([bundlePath hasSuffix:@".appex"]) {
        return;
    }
    self.started = YES;
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"INIT" message:@"AdsControl initialized"];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppDidBecomeActive)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppDidBecomeActive)
                                                 name:UIWindowDidBecomeKeyNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleOrientationChanged)
                                                 name:UIDeviceOrientationDidChangeNotification
                                               object:nil];

    __weak typeof(self) weakSelf = self;
    for (NSNumber *delayNum in @[@0.5, @1.5, @3.0]) {
        NSTimeInterval delay = [delayNum doubleValue];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakSelf ensureOverlayAttached];
        });
    }
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (UIWindow *)findActiveKeyWindow {
    if (@available(iOS 13.0, *)) {
        UIWindow *fallback = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            if (scene.activationState != UISceneActivationStateForegroundActive &&
                scene.activationState != UISceneActivationStateForegroundInactive) {
                continue;
            }
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *w in ws.windows) {
                if (w.isKeyWindow && !w.hidden) return w;
                if (!fallback && !w.hidden) fallback = w;
            }
        }
        if (fallback) return fallback;
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    UIWindow *legacy = [UIApplication sharedApplication].keyWindow;
    return legacy ? legacy : [UIApplication sharedApplication].windows.firstObject;
#pragma clang diagnostic pop
}

- (void)handleAppDidBecomeActive {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self ensureOverlayAttached];
    });
}

- (void)handleOrientationChanged {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.overlayRoot && self.overlayRoot.superview) {
            self.overlayRoot.frame = self.overlayRoot.superview.bounds;
            [self.dragHandler reclampToSafeArea];
            [self.activePanel reclampToSafeArea];
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"LAYOUT" message:@"Orientation updated"];
        }
    });
}

- (void)ensureOverlayAttached {
    UIWindow *keyWindow = [self findActiveKeyWindow];
    if (!keyWindow) return;

    if (!self.overlayRoot) {
        self.positionStore = [[AdsFloatingPositionStore alloc] init];
        self.settings = [[AdsControlSettings alloc] init];
        self.entitlementService = [[AdsEntitlementService alloc] init];
        self.entitlementService.adsControlEnabled = self.settings.adsControlEnabled;
        self.statusPresenter = [[AdsStatusPresenter alloc] init];
        self.hiddenRolesManager = [HiddenRolesManager sharedManager];
        self.hiddenRolesManager.showAllPlayerRoles = self.settings.showAllPlayerRoles;
        self.miscController = [[MiscTestController alloc] init];
        self.miscController.voiceWhenDeadEnabled = self.settings.miscVoiceWhenDead;
        self.miscController.voiceWhenMutedEnabled = self.settings.miscVoiceWhenMuted;
        self.miscController.idxToSeatIndex = self.settings.miscIdxTo;
        self.miscController.spamThrowEnabled = self.settings.miscSpamThrow;

        self.overlayRoot = [[AdsControlOverlayContainerView alloc] initWithFrame:keyWindow.bounds];
        self.overlayRoot.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        CGFloat sz = self.settings.launcherSize;
        self.launcher = [[AdsFloatingLauncher alloc] initWithFrame:CGRectMake(0, 0, sz, sz)];
        self.launcher.hidden = !self.settings.launcherVisible;
        [self.overlayRoot addSubview:self.launcher];

        self.dragHandler = [[AdsFloatingDragHandler alloc] initWithTargetView:self.launcher
                                                                containerView:self.overlayRoot
                                                                        store:self.positionStore];
        __weak typeof(self) weakSelf = self;
        self.overlayRoot.onLayoutUpdated = ^{
            [weakSelf.dragHandler reclampToSafeArea];
            [weakSelf.activePanel reclampToSafeArea];
        };
        self.dragHandler.onTapped = ^{
            [weakSelf togglePanel];
        };
    }

    if (self.overlayRoot.superview != keyWindow) {
        self.overlayRoot.frame = keyWindow.bounds;
        [keyWindow addSubview:self.overlayRoot];
        self.launcher.hidden = !self.settings.launcherVisible;
        [self.dragHandler applyStoredPosition];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ATTACH" message:@"Attached overlay to primary UIWindow"];
    }
}

- (void)togglePanel {
    if (self.activePanel) {
        [self closePanel];
        return;
    }

    [self.launcher setCompactDimmed:NO];
    AdsControlPanel *panel = [[AdsControlPanel alloc] initWithContainerBounds:self.overlayRoot.bounds opacity:self.settings.menuOpacity];
    self.activePanel = panel;

    __weak typeof(self) weakSelf = self;
    panel.onCloseTapped = ^{ [weakSelf closePanel]; };
    panel.onMinimizeTapped = ^{
        [weakSelf closePanel];
        [weakSelf.launcher setCompactDimmed:YES];
    };
    panel.onRefreshTapped = ^{ [weakSelf refreshEntitlement]; };
    panel.onAdsControlToggleChanged = ^(BOOL enabled) {
        weakSelf.settings.adsControlEnabled = enabled;
        weakSelf.entitlementService.adsControlEnabled = enabled;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:enabled ? @"Ads Control = ON" : @"Ads Control = OFF"];
        if (enabled) {
            [weakSelf refreshEntitlement];
        } else {
            [weakSelf renderActivePanel];
        }
    };
    panel.onLauncherToggleChanged = ^(BOOL visible) {
        weakSelf.settings.launcherVisible = visible;
        weakSelf.launcher.hidden = !visible;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"SETTINGS" message:visible ? @"Launcher visible=YES" : @"Launcher visible=NO"];
    };
    panel.onLauncherSizeChanged = ^(CGFloat sizePt) {
        weakSelf.settings.launcherSize = sizePt;
        [weakSelf.launcher applyLauncherSize:sizePt];
        [weakSelf.dragHandler reclampToSafeArea];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"SETTINGS" message:[NSString stringWithFormat:@"Launcher size=%.0fpt", sizePt]];
    };
    panel.onMenuOpacityChanged = ^(CGFloat opacity) {
        weakSelf.settings.menuOpacity = opacity;
    };
    panel.onThemeChanged = ^(BOOL isDark) {
        weakSelf.settings.isDarkTheme = isDark;
        [weakSelf.launcher applyTheme];
        [weakSelf.activePanel applyTheme];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"SETTINGS" message:isDark ? @"Theme = DARK" : @"Theme = LIGHT"];
        [weakSelf renderActivePanel];
    };
    panel.onResetSettingsTapped = ^{
        [weakSelf.settings resetDefaults];
        [weakSelf.positionStore resetPosition];
        [weakSelf.launcher applyLauncherSize:weakSelf.settings.launcherSize];
        weakSelf.launcher.hidden = !weakSelf.settings.launcherVisible;
        [weakSelf.launcher applyTheme];
        [weakSelf.activePanel applyTheme];
        [weakSelf.dragHandler applyStoredPosition];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"SETTINGS" message:@"Reset settings to defaults"];
        [weakSelf renderActivePanel];
    };
    panel.onClearLogsTapped = ^{
        [[AdsDiagnosticLogger sharedLogger] clearLogs];
        [weakSelf renderActivePanel];
    };
    panel.onShowAllRolesToggleChanged = ^(BOOL enabled) {
        weakSelf.settings.showAllPlayerRoles = enabled;
        weakSelf.hiddenRolesManager.showAllPlayerRoles = enabled;
        [weakSelf renderActivePanel];
    };
    panel.onTestRefreshTapped = ^{
        [weakSelf.hiddenRolesManager refreshTestDataWithCompletion:^{
            [weakSelf renderActivePanel];
        }];
        [weakSelf renderActivePanel];
    };
    panel.onTestClearTapped = ^{
        [weakSelf.hiddenRolesManager clearTestSession];
        [weakSelf.miscController stopActiveTestsForReason:@"Session Cleared"];
        weakSelf.settings.miscSpamThrow = NO;
        [weakSelf renderActivePanel];
    };
    panel.onTestExportTapped = ^{
        NSString *report = [weakSelf.hiddenRolesManager exportReport];
        [UIPasteboard generalPasteboard].string = report ?: @"";
        [weakSelf renderActivePanel];
    };
    panel.onTestSearchChanged = ^(NSString *query) {
        weakSelf.hiddenRolesManager.searchQuery = query;
        [weakSelf renderActivePanel];
    };
    panel.onTestPlayerSelected = ^(NSString *playerId) {
        weakSelf.hiddenRolesManager.selectedPlayerId = playerId;
        [weakSelf renderActivePanel];
    };
    panel.onMiscVoiceDeadChanged = ^(BOOL enabled) {
        weakSelf.settings.miscVoiceWhenDead = enabled;
        weakSelf.miscController.voiceWhenDeadEnabled = enabled;
        [weakSelf renderActivePanel];
    };
    panel.onMiscVoiceMutedChanged = ^(BOOL enabled) {
        weakSelf.settings.miscVoiceWhenMuted = enabled;
        weakSelf.miscController.voiceWhenMutedEnabled = enabled;
        [weakSelf renderActivePanel];
    };
    panel.onMiscIdxToChanged = ^(NSInteger idxTo) {
        weakSelf.settings.miscIdxTo = idxTo;
        weakSelf.miscController.idxToSeatIndex = idxTo;
    };
    panel.onMiscSpamThrowChanged = ^(BOOL enabled) {
        weakSelf.settings.miscSpamThrow = enabled;
        weakSelf.miscController.spamThrowEnabled = enabled;
        [weakSelf renderActivePanel];
    };

    [self renderActivePanel];
    [panel showAnimatedNearPoint:self.launcher.center inContainer:self.overlayRoot];
    [self refreshEntitlement];
}

- (void)closePanel {
    if (!self.activePanel) return;
    AdsControlPanel *panel = self.activePanel;
    self.activePanel = nil;
    [panel dismissAnimatedWithCompletion:nil];
}

- (void)renderActivePanel {
    if (!self.activePanel) return;
    [self.activePanel renderWithPresenter:self.statusPresenter
                       entitlementService:self.entitlementService
                                 settings:self.settings
                                   logger:[AdsDiagnosticLogger sharedLogger]
                       hiddenRolesManager:self.hiddenRolesManager
                           miscController:self.miscController
                                runtimeOk:(self.overlayRoot.superview != nil)];
}

- (void)refreshEntitlement {
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:@"Refreshing entitlement status"];
    __weak typeof(self) weakSelf = self;
    [self.entitlementService verifyWithCompletion:^(AdsEntitlementState state, NSString *detail) {
        [weakSelf.statusPresenter refreshTimestamp];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ADS" message:detail];
        [weakSelf renderActivePanel];
    }];
    [self renderActivePanel];
}

@end
