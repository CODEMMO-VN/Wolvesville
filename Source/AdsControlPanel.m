#import "AdsControlPanel.h"
#import "AdsOverlayTheme.h"
#import "AdsStatusPresenter.h"
#import "AdsLogoData.h"

@interface AdsControlPanel () <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIScrollView *bodyScrollView;
@property (nonatomic, strong) UIButton *refreshButton;
@property (nonatomic, strong) UILabel *entitlementLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UISwitch *launcherToggleSwitch;
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, assign) CGPoint dragStartCenter;
@end

@implementation AdsControlPanel

- (instancetype)initWithContainerBounds:(CGRect)bounds {
    CGFloat width = MIN(276.0, MAX(220.0, CGRectGetWidth(bounds) - 24.0));
    CGFloat height = MIN(266.0, MAX(200.0, CGRectGetHeight(bounds) - 24.0));
    self = [super initWithFrame:CGRectMake(0, 0, width, height)];
    if (self) {
        self.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
        self.layer.cornerRadius = 12.0;
        self.layer.borderWidth = 1.0;
        self.layer.borderColor = [UIColor colorWithWhite:0.20 alpha:1.0].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.65f;
        self.layer.shadowRadius = 16.0;
        self.layer.shadowOffset = CGSizeMake(0, 8);

        [self buildLayoutWithWidth:width height:height];
    }
    return self;
}

- (void)buildLayoutWithWidth:(CGFloat)width height:(CGFloat)height {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 42.0)];
    header.backgroundColor = [UIColor clearColor];
    UIPanGestureRecognizer *drag = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleHeaderPan:)];
    drag.delegate = self;
    drag.cancelsTouchesInView = NO;
    [header addGestureRecognizer:drag];
    [self addSubview:header];

    NSData *pngData = [NSData dataWithBytesNoCopy:(void *)kAdsNinjaLogoPng
                                           length:kAdsNinjaLogoPngLen
                                     freeWhenDone:NO];
    UIImageView *logoView = [[UIImageView alloc] initWithFrame:CGRectMake(12.0, 9.0, 24.0, 24.0)];
    logoView.image = [UIImage imageWithData:pngData];
    logoView.contentMode = UIViewContentModeScaleAspectFill;
    logoView.layer.cornerRadius = 12.0;
    logoView.clipsToBounds = YES;
    [header addSubview:logoView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(44.0, 11.0, width - 112.0, 20.0)];
    title.text = @"Ads Control";
    title.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightSemibold];
    title.textColor = [AdsOverlayTheme textPrimaryColor];
    [header addSubview:title];

    UIButton *minBtn = [self makeHeaderButtonWithTitle:@"_" frame:CGRectMake(width - 62.0, 8.0, 26.0, 26.0)];
    [minBtn addTarget:self action:@selector(handleMinimize) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:minBtn];

    UIButton *closeBtn = [self makeHeaderButtonWithTitle:@"X" frame:CGRectMake(width - 32.0, 8.0, 26.0, 26.0)];
    [closeBtn addTarget:self action:@selector(handleClose) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:closeBtn];

    UIView *divider = [[UIView alloc] initWithFrame:CGRectMake(0, 42.0, width, 1.0)];
    divider.backgroundColor = [UIColor colorWithWhite:0.16 alpha:1.0];
    [self addSubview:divider];

    _bodyScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 43.0, width, MAX(0.0, height - 43.0))];
    _bodyScrollView.showsVerticalScrollIndicator = YES;
    [self addSubview:_bodyScrollView];

    CGFloat pad = 12.0;
    CGFloat cardW = width - pad * 2.0;

    // Card 1: Status + Refresh
    UIView *statusCard = [self makeCardWithFrame:CGRectMake(pad, 10.0, cardW, 92.0)];
    [_bodyScrollView addSubview:statusCard];

    _statusDot = [[UIView alloc] initWithFrame:CGRectMake(12.0, 15.0, 8.0, 8.0)];
    _statusDot.layer.cornerRadius = 4.0;
    _statusDot.backgroundColor = [AdsOverlayTheme statusUnavailableColor];
    [statusCard addSubview:_statusDot];

    _entitlementLabel = [[UILabel alloc] initWithFrame:CGRectMake(26.0, 10.0, cardW - 38.0, 18.0)];
    _entitlementLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    _entitlementLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    [statusCard addSubview:_entitlementLabel];

    _detailLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 31.0, cardW - 24.0, 16.0)];
    _detailLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightRegular];
    _detailLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    _detailLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    [statusCard addSubview:_detailLabel];

    _refreshButton = [self makeMonoButton:@"Kiểm tra lại" frame:CGRectMake(12.0, 53.0, cardW - 24.0, 29.0)];
    [_refreshButton addTarget:self action:@selector(handleRefresh) forControlEvents:UIControlEventTouchUpInside];
    [statusCard addSubview:_refreshButton];

    // Card 2: Monochrome Switch + Official Purchase
    UIView *ctrlCard = [self makeCardWithFrame:CGRectMake(pad, 112.0, cardW, 94.0)];
    [_bodyScrollView addSubview:ctrlCard];

    UILabel *toggleLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 12.0, cardW - 76.0, 22.0)];
    toggleLbl.text = @"Hiển thị nút nổi";
    toggleLbl.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightMedium];
    toggleLbl.textColor = [AdsOverlayTheme textPrimaryColor];
    [ctrlCard addSubview:toggleLbl];

    _launcherToggleSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _launcherToggleSwitch.onTintColor = [UIColor whiteColor];
    _launcherToggleSwitch.thumbTintColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    _launcherToggleSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _launcherToggleSwitch.center = CGPointMake(cardW - 34.0, 23.0);
    [_launcherToggleSwitch addTarget:self action:@selector(handleToggleChanged:) forControlEvents:UIControlEventValueChanged];
    [ctrlCard addSubview:_launcherToggleSwitch];

    UIButton *buyBtn = [self makeMonoButton:@"Mua Remove Ads (Trong Game)" frame:CGRectMake(12.0, 52.0, cardW - 24.0, 30.0)];
    [buyBtn addTarget:self action:@selector(handleOpenPurchase) forControlEvents:UIControlEventTouchUpInside];
    [ctrlCard addSubview:buyBtn];

    _bodyScrollView.contentSize = CGSizeMake(width, 218.0);
}

- (UIView *)makeCardWithFrame:(CGRect)frame {
    UIView *card = [[UIView alloc] initWithFrame:frame];
    card.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    card.layer.cornerRadius = 9.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:0.18 alpha:1.0].CGColor;
    return card;
}

- (UIButton *)makeHeaderButtonWithTitle:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    btn.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    btn.layer.cornerRadius = 6.0;
    btn.layer.borderWidth = 1.0;
    btn.layer.borderColor = [UIColor colorWithWhite:0.20 alpha:1.0].CGColor;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];
    return btn;
}

- (UIButton *)makeMonoButton:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    btn.backgroundColor = [UIColor colorWithWhite:0.12 alpha:1.0];
    btn.layer.cornerRadius = 7.0;
    btn.layer.borderWidth = 1.0;
    btn.layer.borderColor = [UIColor colorWithWhite:0.28 alpha:1.0].CGColor;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
    return btn;
}

- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
            launcherVisible:(BOOL)launcherVisible {
    NSString *stateStr = [presenter labelForEntitlementState:entitlement.currentState];
    self.entitlementLabel.text = [NSString stringWithFormat:@"Remove Ads: %@", stateStr];
    self.detailLabel.text = entitlement.verificationDetail;
    self.launcherToggleSwitch.on = launcherVisible;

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
- (void)handleToggleChanged:(UISwitch *)sender {
    if (self.onLauncherToggleChanged) self.onLauncherToggleChanged(sender.isOn);
}

@end
