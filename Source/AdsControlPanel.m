#import "AdsControlPanel.h"
#import "AdsOverlayTheme.h"
#import "AdsStatusPresenter.h"

@interface AdsControlPanel () <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIScrollView *bodyScrollView;
@property (nonatomic, strong) UIButton *refreshButton;
@property (nonatomic, strong) UILabel *currentAdLabel;
@property (nonatomic, strong) UILabel *interstitialLabel;
@property (nonatomic, strong) UILabel *rewardedLabel;
@property (nonatomic, strong) UILabel *lastUpdateLabel;
@property (nonatomic, strong) UILabel *entitlementLabel;
@property (nonatomic, strong) UILabel *verificationLabel;
@property (nonatomic, strong) UILabel *purchaseInfoLabel;
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, assign) CGPoint dragStartCenter;
@end

@implementation AdsControlPanel

- (instancetype)initWithContainerBounds:(CGRect)bounds {
    CGFloat width = MIN(292.0, MAX(220.0, CGRectGetWidth(bounds) - 24.0));
    CGFloat height = MIN(352.0, MAX(220.0, CGRectGetHeight(bounds) - 24.0));
    self = [super initWithFrame:CGRectMake(0, 0, width, height)];
    if (self) {
        self.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
        self.layer.cornerRadius = 14.0;
        self.layer.borderWidth = 1.0;
        self.layer.borderColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.55].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.55f;
        self.layer.shadowRadius = 14.0;
        self.layer.shadowOffset = CGSizeMake(0, 6);

        [self buildLayoutWithWidth:width height:height];
    }
    return self;
}

- (void)buildLayoutWithWidth:(CGFloat)width height:(CGFloat)height {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 40.0)];
    header.backgroundColor = [UIColor clearColor];
    UIPanGestureRecognizer *drag = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleHeaderPan:)];
    drag.delegate = self;
    drag.cancelsTouchesInView = NO;
    [header addGestureRecognizer:drag];
    [self addSubview:header];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(14.0, 10.0, width - 84.0, 20.0)];
    title.text = @"ADS CONTROL PANEL";
    title.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
    title.textColor = [AdsOverlayTheme accentCyanColor];
    [header addSubview:title];

    UIButton *minBtn = [self makeHeaderButtonWithTitle:@"_" frame:CGRectMake(width - 62.0, 7.0, 26.0, 26.0)];
    [minBtn addTarget:self action:@selector(handleMinimize) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:minBtn];

    UIButton *closeBtn = [self makeHeaderButtonWithTitle:@"X" frame:CGRectMake(width - 32.0, 7.0, 26.0, 26.0)];
    [closeBtn addTarget:self action:@selector(handleClose) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:closeBtn];

    UIView *divider = [[UIView alloc] initWithFrame:CGRectMake(12.0, 40.0, width - 24.0, 1.0)];
    divider.backgroundColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.25];
    [self addSubview:divider];

    _bodyScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 41.0, width, MAX(0.0, height - 41.0))];
    _bodyScrollView.showsVerticalScrollIndicator = YES;
    _bodyScrollView.alwaysBounceVertical = NO;
    [self addSubview:_bodyScrollView];

    CGFloat y = 10.0;
    y = [self addSectionHeader:@"ADVERTISING STATUS" atY:y width:width inParent:_bodyScrollView];
    _currentAdLabel = [self addValueRow:@"Current Ad Status:" atY:y width:width inParent:_bodyScrollView]; y += 22.0;
    _interstitialLabel = [self addValueRow:@"Interstitial Status:" atY:y width:width inParent:_bodyScrollView]; y += 22.0;
    _rewardedLabel = [self addValueRow:@"Rewarded Status:" atY:y width:width inParent:_bodyScrollView]; y += 22.0;
    _lastUpdateLabel = [self addValueRow:@"Last Status Update:" atY:y width:width inParent:_bodyScrollView]; y += 28.0;

    y = [self addSectionHeader:@"REMOVE ADS" atY:y width:width inParent:_bodyScrollView];
    _statusDot = [[UIView alloc] initWithFrame:CGRectMake(14.0, y + 5.0, 8.0, 8.0)];
    _statusDot.layer.cornerRadius = 4.0;
    _statusDot.backgroundColor = [AdsOverlayTheme statusUnavailableColor];
    [_bodyScrollView addSubview:_statusDot];

    _entitlementLabel = [[UILabel alloc] initWithFrame:CGRectMake(28.0, y, width - 42.0, 18.0)];
    _entitlementLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightSemibold];
    _entitlementLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    [_bodyScrollView addSubview:_entitlementLabel];
    y += 22.0;

    _verificationLabel = [self addValueRow:@"Verification:" atY:y width:width inParent:_bodyScrollView]; y += 22.0;
    _purchaseInfoLabel = [self addValueRow:@"Official Purchase:" atY:y width:width inParent:_bodyScrollView]; y += 30.0;

    y = [self addSectionHeader:@"TOOLS" atY:y width:width inParent:_bodyScrollView];
    CGFloat btnW = (width - 34.0) * 0.5;
    _refreshButton = [self makeActionButton:@"Refresh Status"
                                     accent:[AdsOverlayTheme accentCyanColor]
                                      frame:CGRectMake(12.0, y, btnW, 32.0)];
    [_refreshButton addTarget:self action:@selector(handleRefresh) forControlEvents:UIControlEventTouchUpInside];
    [_bodyScrollView addSubview:_refreshButton];

    UIButton *buyBtn = [self makeActionButton:@"Official Purchase"
                                       accent:[AdsOverlayTheme accentGoldColor]
                                        frame:CGRectMake(22.0 + btnW, y, btnW, 32.0)];
    [buyBtn addTarget:self action:@selector(handleOpenPurchase) forControlEvents:UIControlEventTouchUpInside];
    [_bodyScrollView addSubview:buyBtn];
    _bodyScrollView.contentSize = CGSizeMake(width, y + 44.0);
}

- (CGFloat)addSectionHeader:(NSString *)title atY:(CGFloat)y width:(CGFloat)width inParent:(UIView *)parent {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14.0, y, width - 28.0, 16.0)];
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightBold];
    lbl.textColor = [AdsOverlayTheme accentGoldColor];
    [parent addSubview:lbl];
    return y + 20.0;
}

- (UILabel *)addValueRow:(NSString *)prefix atY:(CGFloat)y width:(CGFloat)width inParent:(UIView *)parent {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(14.0, y, width - 28.0, 18.0)];
    lbl.text = prefix;
    lbl.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    lbl.textColor = [AdsOverlayTheme textSecondaryColor];
    lbl.lineBreakMode = NSLineBreakByTruncatingTail;
    [parent addSubview:lbl];
    return lbl;
}

- (UIButton *)makeHeaderButtonWithTitle:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    btn.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    btn.layer.cornerRadius = 6.0;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    return btn;
}

- (UIButton *)makeActionButton:(NSString *)title accent:(UIColor *)accent frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    btn.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    btn.layer.cornerRadius = 8.0;
    btn.layer.borderWidth = 1.0;
    btn.layer.borderColor = [accent colorWithAlphaComponent:0.60].CGColor;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:accent forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
    return btn;
}

- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement {
    self.currentAdLabel.text = [NSString stringWithFormat:@"Current Ad: %@", presenter.currentAdStatus];
    self.interstitialLabel.text = [NSString stringWithFormat:@"Interstitial: %@", presenter.interstitialStatus];
    self.rewardedLabel.text = [NSString stringWithFormat:@"Rewarded: %@", presenter.rewardedStatus];
    self.lastUpdateLabel.text = [NSString stringWithFormat:@"Updated: %@", presenter.lastUpdatedString];

    NSString *stateStr = [presenter labelForEntitlementState:entitlement.currentState];
    self.entitlementLabel.text = [NSString stringWithFormat:@"Remove Ads: %@", stateStr];
    self.verificationLabel.text = [NSString stringWithFormat:@"Verification: %@", entitlement.verificationDetail];
    self.purchaseInfoLabel.text = @"Purchase: Use Home -> Remove Ads IAP";

    if (self.refreshButton) {
        self.refreshButton.enabled = !entitlement.isChecking;
        self.refreshButton.alpha = entitlement.isChecking ? 0.55 : 1.0;
    }

    switch (entitlement.currentState) {
        case AdsEntitlementStateActive:
            self.statusDot.backgroundColor = [AdsOverlayTheme statusActiveColor];
            break;
        case AdsEntitlementStateInactive:
            self.statusDot.backgroundColor = [AdsOverlayTheme statusInactiveColor];
            break;
        case AdsEntitlementStateChecking:
            self.statusDot.backgroundColor = [AdsOverlayTheme accentCyanColor];
            break;
        case AdsEntitlementStateUnavailable:
        default:
            self.statusDot.backgroundColor = [AdsOverlayTheme statusUnavailableColor];
            break;
    }
}

- (void)showAnimatedNearPoint:(CGPoint)anchorPoint inContainer:(UIView *)container {
    UIEdgeInsets insets = container.safeAreaInsets;
    CGRect bounds = container.bounds;
    CGFloat halfW = CGRectGetWidth(self.bounds) * 0.5;
    CGFloat halfH = CGRectGetHeight(self.bounds) * 0.5;

    CGFloat cx = anchorPoint.x - halfW - 32.0;
    if (cx - halfW < insets.left + 8.0) cx = anchorPoint.x + halfW + 32.0;
    cx = MIN(MAX(cx, insets.left + halfW + 8.0), CGRectGetWidth(bounds) - insets.right - halfW - 8.0);
    CGFloat cy = MIN(MAX(anchorPoint.y, insets.top + halfH + 8.0), CGRectGetHeight(bounds) - insets.bottom - halfH - 8.0);

    self.center = CGPointMake(cx, cy);
    self.alpha = 0.0;
    self.transform = CGAffineTransformMakeScale(0.92, 0.92);
    [container addSubview:self];

    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.18 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionBeginFromCurrentState animations:^{
        weakSelf.alpha = 1.0;
        weakSelf.transform = CGAffineTransformIdentity;
    } completion:nil];
}

- (void)dismissAnimatedWithCompletion:(void (^)(void))completion {
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.14 delay:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{
        weakSelf.alpha = 0.0;
        weakSelf.transform = CGAffineTransformMakeScale(0.92, 0.92);
    } completion:^(BOOL finished) {
        [weakSelf removeFromSuperview];
        if (completion) completion();
    }];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    return ![touch.view isKindOfClass:[UIControl class]];
}

- (void)reclampToSafeArea {
    UIView *container = self.superview;
    if (!container) return;
    UIEdgeInsets insets = container.safeAreaInsets;
    CGFloat halfW = CGRectGetWidth(self.bounds) * 0.5;
    CGFloat halfH = CGRectGetHeight(self.bounds) * 0.5;
    CGFloat minX = insets.left + halfW + 8.0;
    CGFloat maxX = CGRectGetWidth(container.bounds) - insets.right - halfW - 8.0;
    CGFloat minY = insets.top + halfH + 8.0;
    CGFloat maxY = CGRectGetHeight(container.bounds) - insets.bottom - halfH - 8.0;
    if (maxX < minX) maxX = minX = CGRectGetWidth(container.bounds) * 0.5;
    if (maxY < minY) maxY = minY = CGRectGetHeight(container.bounds) * 0.5;
    self.center = CGPointMake(MIN(MAX(self.center.x, minX), maxX),
                              MIN(MAX(self.center.y, minY), maxY));
}

- (void)handleHeaderPan:(UIPanGestureRecognizer *)pan {
    UIView *container = self.superview;
    if (!container) return;
    if (pan.state == UIGestureRecognizerStateBegan) {
        self.dragStartCenter = self.center;
    } else if (pan.state == UIGestureRecognizerStateChanged) {
        CGPoint t = [pan translationInView:container];
        UIEdgeInsets insets = container.safeAreaInsets;
        CGFloat halfW = CGRectGetWidth(self.bounds) * 0.5;
        CGFloat halfH = CGRectGetHeight(self.bounds) * 0.5;
        CGFloat nx = MIN(MAX(self.dragStartCenter.x + t.x, insets.left + halfW + 8.0),
                         CGRectGetWidth(container.bounds) - insets.right - halfW - 8.0);
        CGFloat ny = MIN(MAX(self.dragStartCenter.y + t.y, insets.top + halfH + 8.0),
                         CGRectGetHeight(container.bounds) - insets.bottom - halfH - 8.0);
        self.center = CGPointMake(nx, ny);
    }
}

- (void)handleClose { if (self.onCloseTapped) self.onCloseTapped(); }
- (void)handleMinimize { if (self.onMinimizeTapped) self.onMinimizeTapped(); }
- (void)handleRefresh { if (self.onRefreshTapped) self.onRefreshTapped(); }
- (void)handleOpenPurchase { if (self.onOpenPurchaseTapped) self.onOpenPurchaseTapped(); }

@end
