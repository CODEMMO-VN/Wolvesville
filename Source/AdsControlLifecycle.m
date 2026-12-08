#import "AdsControlLifecycle.h"
#import "AdsFloatingLauncher.h"
#import "AdsFloatingDragHandler.h"
#import "AdsFloatingPositionStore.h"
#import "AdsControlPanel.h"
#import "AdsEntitlementService.h"
#import "AdsStatusPresenter.h"

@interface AdsControlOverlayContainerView : UIView
@property (nonatomic, copy, nullable) void (^onLayoutUpdated)(void);
@end

@implementation AdsControlOverlayContainerView
// Pass-through touches outside launcher and panel so gameplay input is never blocked.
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
@property (nonatomic, strong, nullable) AdsControlPanel *activePanel;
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
    // Skip app extensions (.appex); allow ESign-re-signed Bundle IDs when injected into the target app bundle.
    NSString *bundlePath = [[NSBundle mainBundle] bundlePath];
    if ([bundlePath hasSuffix:@".appex"]) {
        return;
    }
    self.started = YES;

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
            if (![scene isKindOfClass:[UIWindowScene class]]) {
                continue;
            }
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
    if (!legacy) {
        legacy = [UIApplication sharedApplication].windows.firstObject;
    }
    return legacy;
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
        self.statusPresenter = [[AdsStatusPresenter alloc] init];

        self.overlayRoot = [[AdsControlOverlayContainerView alloc] initWithFrame:keyWindow.bounds];
        self.overlayRoot.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        self.launcher = [[AdsFloatingLauncher alloc] initWithFrame:CGRectMake(0, 0, 48.0, 48.0)];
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
        [self.overlayRoot removeFromSuperview];
        self.overlayRoot.frame = keyWindow.bounds;
        [keyWindow addSubview:self.overlayRoot];
        [self.dragHandler applyStoredPosition];
    } else {
        [keyWindow bringSubviewToFront:self.overlayRoot];
    }
}

- (void)togglePanel {
    if (self.activePanel) {
        [self closePanel];
        return;
    }

    [self.launcher setCompactDimmed:NO];
    AdsControlPanel *panel = [[AdsControlPanel alloc] initWithContainerBounds:self.overlayRoot.bounds];
    self.activePanel = panel;

    __weak typeof(self) weakSelf = self;
    panel.onCloseTapped = ^{ [weakSelf closePanel]; };
    panel.onMinimizeTapped = ^{
        [weakSelf closePanel];
        [weakSelf.launcher setCompactDimmed:YES];
    };
    panel.onRefreshTapped = ^{ [weakSelf refreshEntitlement]; };
    panel.onOpenPurchaseTapped = ^{
        [weakSelf.statusPresenter updateAdStatus:@"Use in-game Home -> Remove Ads"
                                    interstitial:@"Managed by DataAdmin"
                                        rewarded:@"Opt-in only"];
        [weakSelf.activePanel renderWithPresenter:weakSelf.statusPresenter
                               entitlementService:weakSelf.entitlementService
                                  launcherVisible:weakSelf.settings.launcherVisible];
    };
    panel.onLauncherToggleChanged = ^(BOOL visible) {
        weakSelf.settings.launcherVisible = visible;
        weakSelf.launcher.hidden = !visible;
    };

    [panel renderWithPresenter:self.statusPresenter
            entitlementService:self.entitlementService
               launcherVisible:self.settings.launcherVisible];
    [panel showAnimatedNearPoint:self.launcher.center inContainer:self.overlayRoot];
    [self refreshEntitlement];
}

- (void)closePanel {
    if (!self.activePanel) return;
    AdsControlPanel *panel = self.activePanel;
    self.activePanel = nil;
    [panel dismissAnimatedWithCompletion:nil];
}

- (void)refreshEntitlement {
    __weak typeof(self) weakSelf = self;
    [self.entitlementService verifyWithCompletion:^(AdsEntitlementState state, NSString *detail) {
        if (weakSelf.activePanel) {
            [weakSelf.activePanel renderWithPresenter:weakSelf.statusPresenter
                                   entitlementService:weakSelf.entitlementService
                                      launcherVisible:weakSelf.settings.launcherVisible];
        }
    }];
    if (self.activePanel) {
        [self.activePanel renderWithPresenter:self.statusPresenter
                           entitlementService:self.entitlementService
                              launcherVisible:self.settings.launcherVisible];
    }
}

@end
