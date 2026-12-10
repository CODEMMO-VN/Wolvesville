#import "AdsControlLifecycle.h"
#import "AdsFloatingLauncher.h"
#import "AdsFloatingDragHandler.h"
#import "AdsFloatingPositionStore.h"
#import "AdsControlPanel.h"
#import "AdsEntitlementService.h"
#import "AdsStatusPresenter.h"
#import "AdsDiagnosticLogger.h"
#import "MiscManager.h"
#import "F002OutToHomeManager.h"
#import "AnonymousIdentityManager.h"
#import "SpamChatManager.h"
#import "ToolkitDebugManager.h"
#import "Il2CppRuntimeBridge.h"

@interface AdsControlOverlayWindow : UIWindow
@end

@implementation AdsControlOverlayWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    if (hit == self || hit == self.rootViewController.view) {
        return nil;
    }
    return hit;
}
@end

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
@property (nonatomic, strong, nullable) AdsControlOverlayWindow *overlayWindow;
@property (nonatomic, strong) AdsControlOverlayContainerView *overlayRoot;
@property (nonatomic, strong) AdsFloatingLauncher *launcher;
@property (nonatomic, strong) AdsFloatingDragHandler *dragHandler;
@property (nonatomic, strong) AdsFloatingPositionStore *positionStore;
@property (nonatomic, strong) AdsControlSettings *settings;
@property (nonatomic, strong) AdsEntitlementService *entitlementService;
@property (nonatomic, strong) AdsStatusPresenter *statusPresenter;
@property (nonatomic, strong) MiscManager *miscManager;
@property (nonatomic, strong) F002OutToHomeManager *outToHomeManager;
@property (nonatomic, strong) AnonymousIdentityManager *anonymousIdentityManager;
@property (nonatomic, strong) SpamChatManager *spamChatManager;
@property (nonatomic, strong, nullable) AdsControlPanel *activePanel;
@property (nonatomic, assign) BOOL isMenuOpen;
@property (nonatomic, assign) BOOL hasOpenedMenuOnce;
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
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppWillResignActive)
                                                 name:UIApplicationWillResignActiveNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppDidEnterBackground)
                                                 name:UIApplicationDidEnterBackgroundNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppWillTerminate)
                                                 name:UIApplicationWillTerminateNotification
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
    [self.miscManager stopActiveTestsForReason:@"Lifecycle Dealloc"];
    [self.anonymousIdentityManager stopWatcherForReason:@"Lifecycle Dealloc"];
    [self.spamChatManager handleEnvironmentInterruptedWithReason:@"Lifecycle Dealloc"];
    [[ToolkitDebugManager sharedManager] updateLifecycleState:@"Dealloc"];
    [[ToolkitDebugManager sharedManager].logger flushToDiskAsync];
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
        [[ToolkitDebugManager sharedManager] updateLifecycleState:@"Foreground"];
        [self ensureOverlayAttached];
        if (self.settings.adsControlEnabled) {
            [[Il2CppRuntimeBridge sharedBridge] applyAdsControlTestSuppressionWithEnabled:YES];
        }
        [self.miscManager applyFirstNightCurtainRemovalIfNeeded];
        [self.anonymousIdentityManager startWatcherIfNeeded];
        [self.anonymousIdentityManager refreshNow];
    });
}

- (void)handleAppWillResignActive {
    if ([Il2CppRuntimeBridge isApplicationTerminating]) return;
    if ([NSThread isMainThread]) {
        [[Il2CppRuntimeBridge sharedBridge] flushLoginPreferencesIfNeeded];
    } else {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (![Il2CppRuntimeBridge isApplicationTerminating]) {
                [[Il2CppRuntimeBridge sharedBridge] flushLoginPreferencesIfNeeded];
            }
        });
    }
}

- (void)handleAppDidEnterBackground {
    if (![Il2CppRuntimeBridge isApplicationTerminating] && [NSThread isMainThread]) {
        [[Il2CppRuntimeBridge sharedBridge] flushLoginPreferencesIfNeeded];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![Il2CppRuntimeBridge isApplicationTerminating]) {
            [[Il2CppRuntimeBridge sharedBridge] flushLoginPreferencesIfNeeded];
        }
        [self.outToHomeManager cancelActiveFlowForReason:@"App Backgrounded"];
        [self.miscManager stopActiveTestsForReason:@"App Backgrounded"];
        [self.anonymousIdentityManager stopWatcherForReason:@"App Backgrounded"];
        [self.spamChatManager handleEnvironmentInterruptedWithReason:@"App Backgrounded"];
        [[ToolkitDebugManager sharedManager] handleAppDidEnterBackground];
    });
}

- (void)handleAppWillTerminate {
    // Unity may have already torn down IL2CPP on termination; never invoke IL2CPP here (CRASH-001).
    [Il2CppRuntimeBridge markApplicationTerminating];
    [self.spamChatManager handleEnvironmentInterruptedWithReason:@"App Terminating"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[ToolkitDebugManager sharedManager].logger flushToDiskAsync];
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

    if (!self.overlayWindow) {
        if (@available(iOS 13.0, *)) {
            UIWindowScene *targetScene = keyWindow.windowScene;
            if (!targetScene) {
                for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                    if ([scene isKindOfClass:[UIWindowScene class]]) {
                        targetScene = (UIWindowScene *)scene;
                        break;
                    }
                }
            }
            if (targetScene) {
                self.overlayWindow = [[AdsControlOverlayWindow alloc] initWithWindowScene:targetScene];
            } else {
                self.overlayWindow = [[AdsControlOverlayWindow alloc] initWithFrame:keyWindow.bounds];
            }
        } else {
            self.overlayWindow = [[AdsControlOverlayWindow alloc] initWithFrame:keyWindow.bounds];
        }
        self.overlayWindow.frame = keyWindow.bounds;
        self.overlayWindow.windowLevel = UIWindowLevelStatusBar + 100.0;
        self.overlayWindow.backgroundColor = [UIColor clearColor];
        self.overlayWindow.opaque = NO;
        UIViewController *rootVC = [[UIViewController alloc] init];
        rootVC.view.backgroundColor = [UIColor clearColor];
        rootVC.view.userInteractionEnabled = YES;
        self.overlayWindow.rootViewController = rootVC;
        self.overlayWindow.hidden = NO;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"WINDOW_STATE_CHANGED: created dedicated passthrough overlayWindow"];
    } else {
        if (@available(iOS 13.0, *)) {
            if (keyWindow.windowScene && self.overlayWindow.windowScene != keyWindow.windowScene) {
                self.overlayWindow.windowScene = keyWindow.windowScene;
            }
        }
        if (!CGRectEqualToRect(self.overlayWindow.frame, keyWindow.bounds) && !CGRectIsEmpty(keyWindow.bounds)) {
            self.overlayWindow.frame = keyWindow.bounds;
        }
        if (self.overlayWindow.hidden) {
            self.overlayWindow.hidden = NO;
            [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"WINDOW_STATE_CHANGED: restored overlayWindow.hidden=NO"];
        }
    }

    UIView *hostView = self.overlayWindow.rootViewController.view;
    if (!self.overlayRoot) {
        self.positionStore = [[AdsFloatingPositionStore alloc] init];
        self.settings = [[AdsControlSettings alloc] init];
        self.entitlementService = [[AdsEntitlementService alloc] init];
        self.statusPresenter = [[AdsStatusPresenter alloc] init];
        self.miscManager = [[MiscManager alloc] init];
        self.outToHomeManager = [[F002OutToHomeManager alloc] init];
        self.anonymousIdentityManager = [[AnonymousIdentityManager alloc] init];
        self.spamChatManager = [[SpamChatManager alloc] init];

        self.overlayRoot = [[AdsControlOverlayContainerView alloc] initWithFrame:hostView.bounds];
        self.overlayRoot.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.overlayRoot.userInteractionEnabled = YES;

        CGFloat sz = self.settings.launcherSize;
        self.launcher = [[AdsFloatingLauncher alloc] initWithFrame:CGRectMake(0, 0, sz, sz)];
        self.launcher.hidden = !self.settings.launcherVisible;
        self.launcher.userInteractionEnabled = YES;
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

        // Arm persisted AdsControl suppression AFTER launcher & overlayRoot are constructed
        if (self.settings.adsControlEnabled) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (weakSelf.settings.adsControlEnabled) {
                    weakSelf.entitlementService.adsControlEnabled = YES;
                }
            });
        }
    }

    if (self.overlayRoot.superview != hostView) {
        self.overlayRoot.frame = hostView.bounds;
        [hostView addSubview:self.overlayRoot];
        self.launcher.hidden = !self.settings.launcherVisible;
        [self.dragHandler applyStoredPosition];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"ATTACH" message:@"Attached overlay to dedicated AdsControlOverlayWindow"];
    }
    [hostView bringSubviewToFront:self.overlayRoot];
    [self.overlayRoot bringSubviewToFront:self.launcher];
    if (self.activePanel) {
        [self.overlayRoot bringSubviewToFront:self.activePanel];
    }
}

- (void)togglePanel {
    [self ensureOverlayAttached];
    if (self.activePanel || self.isMenuOpen) {
        [self closePanel];
        return;
    }

    NSString *reqCode = self.hasOpenedMenuOnce ? @"REOPEN_REQUESTED" : @"OPEN_REQUESTED";
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:reqCode];

    if (!self.overlayRoot || CGRectIsEmpty(self.overlayRoot.bounds)) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"REOPEN_FAILED: overlayRoot missing or zero bounds"];
        self.isMenuOpen = NO;
        return;
    }

    [self.launcher setCompactDimmed:NO];
    self.launcher.userInteractionEnabled = YES;
    self.overlayRoot.hidden = NO;
    self.overlayRoot.userInteractionEnabled = YES;

    __weak typeof(self) weakSelf = self;
    AdsControlPanel *panel = [[AdsControlPanel alloc] initWithContainerBounds:self.overlayRoot.bounds
                                                                      opacity:self.settings.menuOpacity
                                                                  miscManager:self.miscManager
                                                             outToHomeManager:self.outToHomeManager
                                                     anonymousIdentityManager:self.anonymousIdentityManager
                                                              spamChatManager:self.spamChatManager];
    self.activePanel = panel;
    self.isMenuOpen = YES;
    self.hasOpenedMenuOnce = YES;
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

    [self renderActivePanel];
    [panel showAnimatedNearPoint:self.launcher.center inContainer:self.overlayRoot];
    [self.overlayRoot bringSubviewToFront:panel];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"OPENED"];
    [self refreshEntitlement];
}

- (void)closePanel {
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"CLOSE_REQUESTED"];
    AdsControlPanel *panel = self.activePanel;
    self.activePanel = nil;
    self.isMenuOpen = NO;
    if (!panel) {
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"CLOSED (already nil)"];
        return;
    }
    [panel cancelPendingDismiss];
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"CLOSED"];
}

- (void)renderActivePanel {
    if (!self.activePanel) return;
    [self.activePanel renderWithPresenter:self.statusPresenter
                       entitlementService:self.entitlementService
                                 settings:self.settings
                                   logger:[AdsDiagnosticLogger sharedLogger]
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
