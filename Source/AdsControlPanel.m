#import "AdsControlPanel.h"
#import "AdsOverlayTheme.h"
#import "AdsStatusPresenter.h"
#import "AdsFloatingPositionStore.h"
#import "AdsDiagnosticLogger.h"
#import "HiddenRolesManager.h"
#import "HiddenRolesSectionView.h"
#import "MiscManager.h"
#import "MiscSectionView.h"
#import "MultiChannelChatManager.h"
#import "MultiChannelChatSectionView.h"
#import "ToolkitDebugSectionView.h"
#import "AdsLogoData.h"

@interface AdsControlPanel () <UIGestureRecognizerDelegate>
@property (nonatomic, assign) CGFloat targetOpacity;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *minimizeButton;
@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UISegmentedControl *tabControl;
@property (nonatomic, strong) UIScrollView *bodyScrollView;
@property (nonatomic, strong) UIView *dashboardPage;
@property (nonatomic, strong) UIView *settingsPage;
@property (nonatomic, strong) UIView *adsPage;
@property (nonatomic, strong) UIView *logsPage;
@property (nonatomic, strong) UIView *testPage;

@property (nonatomic, strong) NSMutableArray<UIView *> *cardViews;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) NSMutableArray<UILabel *> *secondaryLabels;
@property (nonatomic, strong) NSMutableArray<UIButton *> *actionButtons;

// Dash
@property (nonatomic, strong) UILabel *versionValue;
@property (nonatomic, strong) UILabel *initializationValue;
@property (nonatomic, strong) UILabel *runtimeValue;
@property (nonatomic, strong) UILabel *connectionValue;
@property (nonatomic, strong) UILabel *lastCheckValue;
@property (nonatomic, strong) UILabel *diagSummaryValue;

// Set
@property (nonatomic, strong) UISwitch *launcherToggleSwitch;
@property (nonatomic, strong) UISegmentedControl *sizeControl;
@property (nonatomic, strong) UISlider *opacitySlider;
@property (nonatomic, strong) UILabel *opacityValueLabel;
@property (nonatomic, strong) UISegmentedControl *themeControl;

// Ads
@property (nonatomic, strong) UISwitch *adsControlSwitch;
@property (nonatomic, strong) UILabel *entitlementLabel;
@property (nonatomic, strong) UILabel *adsTestStatusLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UIButton *refreshButton;

// Logs
@property (nonatomic, strong) UITextView *logsTextView;
@property (nonatomic, strong) UILabel *clipboardFeedbackLabel;

// Modular TEST tab subviews (no business logic in AdsControlPanel)
@property (nonatomic, strong) HiddenRolesSectionView *hiddenRolesView;
@property (nonatomic, strong) MiscSectionView *miscView;
@property (nonatomic, strong) MultiChannelChatSectionView *multiChannelChatView;
@property (nonatomic, strong) ToolkitDebugSectionView *debugView;

@property (nonatomic, assign) CGPoint dragStartCenter;
@end

@implementation AdsControlPanel

- (instancetype)initWithContainerBounds:(CGRect)bounds
                                opacity:(CGFloat)opacity
                     hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
                            miscManager:(MiscManager *)miscManager
                            chatManager:(MultiChannelChatManager *)chatManager
                 onShowAllRolesChanged:(nullable void (^)(BOOL enabled))onShowAllRolesChanged {
    CGFloat width = MIN(308.0, MAX(240.0, CGRectGetWidth(bounds) - 24.0));
    CGFloat height = MIN(356.0, MAX(220.0, CGRectGetHeight(bounds) - 24.0));
    self = [super initWithFrame:CGRectMake(0, 0, width, height)];
    if (self) {
        _targetOpacity = MIN(MAX(opacity, 0.75), 1.0);
        _cardViews = [NSMutableArray array];
        _primaryLabels = [NSMutableArray array];
        _secondaryLabels = [NSMutableArray array];
        _actionButtons = [NSMutableArray array];

        self.layer.cornerRadius = 12.0;
        self.layer.borderWidth = 1.0;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.45f;
        self.layer.shadowRadius = 12.0;
        self.layer.shadowOffset = CGSizeMake(0, 6);
        self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:12.0].CGPath;

        [self buildLayoutWithWidth:width
                            height:height
                hiddenRolesManager:hiddenRolesManager
                       miscManager:miscManager
                       chatManager:chatManager
             onShowAllRolesChanged:onShowAllRolesChanged];
        [self applyTheme];
    }
    return self;
}

- (void)buildLayoutWithWidth:(CGFloat)width
                      height:(CGFloat)height
          hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
                 miscManager:(MiscManager *)miscManager
                 chatManager:(MultiChannelChatManager *)chatManager
       onShowAllRolesChanged:(nullable void (^)(BOOL enabled))onShowAllRolesChanged {
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 42.0)];
    UIPanGestureRecognizer *drag = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleHeaderPan:)];
    drag.delegate = self;
    drag.cancelsTouchesInView = NO;
    [header addGestureRecognizer:drag];
    [self addSubview:header];

    NSData *pngData = [NSData dataWithBytesNoCopy:(void *)kAdsNinjaLogoPng length:kAdsNinjaLogoPngLen freeWhenDone:NO];
    UIImageView *logoView = [[UIImageView alloc] initWithFrame:CGRectMake(12.0, 9.0, 24.0, 24.0)];
    logoView.image = [UIImage imageWithData:pngData];
    logoView.contentMode = UIViewContentModeScaleAspectFill;
    logoView.layer.cornerRadius = 12.0;
    logoView.clipsToBounds = YES;
    [header addSubview:logoView];

    _titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(44.0, 11.0, width - 114.0, 20.0)];
    _titleLabel.text = @"WOLVESVILLE TOOLKIT";
    _titleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
    [header addSubview:_titleLabel];

    _minimizeButton = [self makeHeaderButtonWithTitle:@"_" frame:CGRectMake(width - 62.0, 8.0, 26.0, 26.0)];
    [_minimizeButton addTarget:self action:@selector(handleMinimize) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:_minimizeButton];

    _closeButton = [self makeHeaderButtonWithTitle:@"X" frame:CGRectMake(width - 32.0, 8.0, 26.0, 26.0)];
    [_closeButton addTarget:self action:@selector(handleClose) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:_closeButton];

    _tabControl = [[UISegmentedControl alloc] initWithItems:@[@"Dash", @"Set", @"Ads", @"Logs", @"TEST"]];
    _tabControl.frame = CGRectMake(12.0, 44.0, width - 24.0, 28.0);
    _tabControl.selectedSegmentIndex = 0;
    [_tabControl addTarget:self action:@selector(handleTabChanged:) forControlEvents:UIControlEventValueChanged];
    [self addSubview:_tabControl];

    _bodyScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 78.0, width, MAX(0.0, height - 78.0))];
    _bodyScrollView.showsVerticalScrollIndicator = YES;
    [self addSubview:_bodyScrollView];

    CGFloat pad = 12.0;
    CGFloat cardW = width - pad * 2.0;

    [self buildDashboardPageWithWidth:width cardW:cardW pad:pad];
    [self buildSettingsPageWithWidth:width cardW:cardW pad:pad];
    [self buildAdsPageWithWidth:width cardW:cardW pad:pad];
    [self buildLogsPageWithWidth:width cardW:cardW pad:pad];
    [self buildTestPageWithWidth:width
                           cardW:cardW
                             pad:pad
              hiddenRolesManager:hiddenRolesManager
                     miscManager:miscManager
                     chatManager:chatManager
           onShowAllRolesChanged:onShowAllRolesChanged];
    [self showTabIndex:0];
}

- (void)buildDashboardPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _dashboardPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 240.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 212.0)];
    [_dashboardPage addSubview:card];

    CGFloat y = 10.0;
    _versionValue = [self addRow:@"Version:" atY:y cardW:cardW inParent:card]; y += 32.0;
    _initializationValue = [self addRow:@"Initialization:" atY:y cardW:cardW inParent:card]; y += 32.0;
    _runtimeValue = [self addRow:@"Runtime:" atY:y cardW:cardW inParent:card]; y += 32.0;
    _connectionValue = [self addRow:@"Connection:" atY:y cardW:cardW inParent:card]; y += 32.0;
    _lastCheckValue = [self addRow:@"Last Check:" atY:y cardW:cardW inParent:card]; y += 32.0;
    _diagSummaryValue = [self addRow:@"Diagnostics:" atY:y cardW:cardW inParent:card];

    UILabel *copyrightLabel = [[UILabel alloc] initWithFrame:CGRectMake(pad, 220.0, cardW, 16.0)];
    copyrightLabel.text = @"© Bùi Văn Cương";
    copyrightLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightRegular];
    copyrightLabel.textAlignment = NSTextAlignmentCenter;
    [self.secondaryLabels addObject:copyrightLabel];
    [_dashboardPage addSubview:copyrightLabel];

    [_bodyScrollView addSubview:_dashboardPage];
}

- (void)buildSettingsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _settingsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 276.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 260.0)];
    [_settingsPage addSubview:card];

    UILabel *visLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 12.0, cardW - 80.0, 22.0)];
    visLbl.text = @"Floating Launcher";
    visLbl.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightMedium];
    [self.primaryLabels addObject:visLbl];
    [card addSubview:visLbl];

    _launcherToggleSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _launcherToggleSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _launcherToggleSwitch.center = CGPointMake(cardW - 34.0, 23.0);
    [_launcherToggleSwitch addTarget:self action:@selector(handleToggleChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_launcherToggleSwitch];

    UILabel *sizeLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 44.0, cardW - 24.0, 16.0)];
    sizeLbl.text = @"Launcher Size";
    sizeLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.secondaryLabels addObject:sizeLbl];
    [card addSubview:sizeLbl];

    _sizeControl = [[UISegmentedControl alloc] initWithItems:@[@"44pt", @"48pt", @"56pt"]];
    _sizeControl.frame = CGRectMake(12.0, 62.0, cardW - 24.0, 26.0);
    [_sizeControl addTarget:self action:@selector(handleSizeChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_sizeControl];

    _opacityValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 96.0, cardW - 24.0, 16.0)];
    _opacityValueLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.secondaryLabels addObject:_opacityValueLabel];
    [card addSubview:_opacityValueLabel];

    _opacitySlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 114.0, cardW - 24.0, 24.0)];
    _opacitySlider.minimumValue = 0.75f;
    _opacitySlider.maximumValue = 1.00f;
    [_opacitySlider addTarget:self action:@selector(handleOpacityChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_opacitySlider];

    UILabel *themeLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 146.0, cardW - 24.0, 16.0)];
    themeLbl.text = @"Theme";
    themeLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.secondaryLabels addObject:themeLbl];
    [card addSubview:themeLbl];

    _themeControl = [[UISegmentedControl alloc] initWithItems:@[@"DARK", @"LIGHT"]];
    _themeControl.frame = CGRectMake(12.0, 164.0, cardW - 24.0, 26.0);
    [_themeControl addTarget:self action:@selector(handleThemeChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_themeControl];

    UIButton *resetBtn = [self makeActionButton:@"Reset Defaults" frame:CGRectMake(12.0, 206.0, cardW - 24.0, 34.0)];
    [resetBtn addTarget:self action:@selector(handleResetSettings) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:resetBtn];
    [_bodyScrollView addSubview:_settingsPage];
}

- (void)buildAdsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _adsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 250.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 232.0)];
    [_adsPage addSubview:card];

    UILabel *swLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 12.0, cardW - 80.0, 22.0)];
    swLbl.text = @"Ads Control";
    swLbl.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    [self.primaryLabels addObject:swLbl];
    [card addSubview:swLbl];

    _adsControlSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _adsControlSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _adsControlSwitch.center = CGPointMake(cardW - 34.0, 23.0);
    [_adsControlSwitch addTarget:self action:@selector(handleAdsControlSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_adsControlSwitch];

    _entitlementLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 44.0, cardW - 24.0, 20.0)];
    _entitlementLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
    [self.primaryLabels addObject:_entitlementLabel];
    [card addSubview:_entitlementLabel];

    _adsTestStatusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 68.0, cardW - 24.0, 20.0)];
    _adsTestStatusLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.secondaryLabels addObject:_adsTestStatusLabel];
    [card addSubview:_adsTestStatusLabel];

    _detailLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 94.0, cardW - 24.0, 72.0)];
    _detailLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    _detailLabel.numberOfLines = 4;
    [self.secondaryLabels addObject:_detailLabel];
    [card addSubview:_detailLabel];

    _refreshButton = [self makeActionButton:@"Refresh Status" frame:CGRectMake(12.0, 182.0, cardW - 24.0, 34.0)];
    [_refreshButton addTarget:self action:@selector(handleRefresh) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:_refreshButton];
    [_bodyScrollView addSubview:_adsPage];
}

- (void)buildLogsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _logsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 240.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 224.0)];
    [_logsPage addSubview:card];

    _logsTextView = [[UITextView alloc] initWithFrame:CGRectMake(8.0, 8.0, cardW - 16.0, 152.0)];
    _logsTextView.editable = NO;
    _logsTextView.font = [UIFont fontWithName:@"Menlo" size:10.0] ?: [UIFont systemFontOfSize:10.0];
    _logsTextView.layer.cornerRadius = 6.0;
    _logsTextView.layer.borderWidth = 0.8;
    [card addSubview:_logsTextView];

    CGFloat btnW = (cardW - 32.0) * 0.5;
    UIButton *copyBtn = [self makeActionButton:@"Copy Logs" frame:CGRectMake(10.0, 168.0, btnW, 30.0)];
    [copyBtn addTarget:self action:@selector(handleCopyLogs) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:copyBtn];

    UIButton *clearBtn = [self makeActionButton:@"Clear Logs" frame:CGRectMake(22.0 + btnW, 168.0, btnW, 30.0)];
    [clearBtn addTarget:self action:@selector(handleClearLogs) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:clearBtn];

    _clipboardFeedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(10.0, 202.0, cardW - 20.0, 14.0)];
    _clipboardFeedbackLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightMedium];
    _clipboardFeedbackLabel.textAlignment = NSTextAlignmentCenter;
    [self.secondaryLabels addObject:_clipboardFeedbackLabel];
    [card addSubview:_clipboardFeedbackLabel];
    [_bodyScrollView addSubview:_logsPage];
}

- (void)buildTestPageWithWidth:(CGFloat)width
                         cardW:(CGFloat)cardW
                           pad:(CGFloat)pad
            hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
                   miscManager:(MiscManager *)miscManager
                   chatManager:(MultiChannelChatManager *)chatManager
         onShowAllRolesChanged:(nullable void (^)(BOOL enabled))onShowAllRolesChanged {
    _testPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 744.0)];

    _hiddenRolesView = [[HiddenRolesSectionView alloc] initWithFrame:CGRectMake(pad, 4.0, cardW, 74.0)
                                                             manager:hiddenRolesManager];
    _hiddenRolesView.onShowAllToggled = onShowAllRolesChanged;
    __weak typeof(self) weakSelf = self;
    __weak MiscManager *weakMisc = miscManager;
    __weak MultiChannelChatManager *weakChat = chatManager;
    hiddenRolesManager.onMatchEnded = ^{
        [weakMisc stopActiveTestsForReason:@"Match Ended"];
        [weakChat clearSessionForReason:@"Match Ended"];
        [weakSelf.miscView render];
        [weakSelf.multiChannelChatView render];
    };
    _hiddenRolesView.onSessionCleared = ^{
        [weakMisc stopActiveTestsForReason:@"Session Cleared"];
        [weakChat clearSessionForReason:@"Session Cleared"];
        [weakSelf.miscView render];
        [weakSelf.multiChannelChatView render];
    };
    [_testPage addSubview:_hiddenRolesView];

    _miscView = [[MiscSectionView alloc] initWithFrame:CGRectMake(pad, 84.0, cardW, 170.0)
                                               manager:miscManager];
    [_testPage addSubview:_miscView];

    _multiChannelChatView = [[MultiChannelChatSectionView alloc] initWithFrame:CGRectMake(pad, 260.0, cardW, 218.0)
                                                                       manager:chatManager];
    [_testPage addSubview:_multiChannelChatView];

    _debugView = [[ToolkitDebugSectionView alloc] initWithFrame:CGRectMake(pad, 484.0, cardW, 250.0)];
    [_testPage addSubview:_debugView];

    [_bodyScrollView addSubview:_testPage];
}

- (void)applyTheme {
    self.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    self.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.titleLabel.textColor = [AdsOverlayTheme textPrimaryColor];

    for (UIButton *hdrBtn in @[self.minimizeButton, self.closeButton]) {
        hdrBtn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        hdrBtn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [hdrBtn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }

    [self styleSegmented:self.tabControl];
    [self styleSegmented:self.sizeControl];
    [self styleSegmented:self.themeControl];

    for (UIView *card in self.cardViews) {
        card.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
        card.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    }
    for (UILabel *lbl in self.primaryLabels) {
        lbl.textColor = [AdsOverlayTheme textPrimaryColor];
    }
    for (UILabel *lbl in self.secondaryLabels) {
        lbl.textColor = [AdsOverlayTheme textSecondaryColor];
    }
    for (UIButton *btn in self.actionButtons) {
        btn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        btn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }

    [self styleSwitch:self.launcherToggleSwitch];
    [self styleSwitch:self.adsControlSwitch];

    self.opacitySlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.opacitySlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];

    self.logsTextView.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    self.logsTextView.textColor = [AdsOverlayTheme textPrimaryColor];
    self.logsTextView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;

    [self.hiddenRolesView applyTheme];
    [self.miscView applyTheme];
    [self.multiChannelChatView applyTheme];
    [self.debugView applyTheme];
}

- (void)styleSwitch:(UISwitch *)sw {
    sw.onTintColor = [AdsOverlayTheme switchOnTintColor];
    sw.thumbTintColor = [AdsOverlayTheme switchThumbColor];
}

- (void)styleSegmented:(UISegmentedControl *)seg {
    seg.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    if (@available(iOS 13.0, *)) {
        seg.selectedSegmentTintColor = [AdsOverlayTheme surfaceElevatedColor];
    }
    [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textSecondaryColor], NSFontAttributeName: [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]} forState:UIControlStateNormal];
    [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textPrimaryColor], NSFontAttributeName: [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold]} forState:UIControlStateSelected];
}

- (void)showTabIndex:(NSInteger)idx {
    self.dashboardPage.hidden = (idx != 0);
    self.settingsPage.hidden = (idx != 1);
    self.adsPage.hidden = (idx != 2);
    self.logsPage.hidden = (idx != 3);
    self.testPage.hidden = (idx != 4);
    CGFloat contentH = 244.0;
    if (idx == 1) contentH = 276.0;
    else if (idx == 2) contentH = 250.0;
    else if (idx == 4) {
        contentH = 744.0;
        [self.hiddenRolesView refreshIfEnabled];
        [self.multiChannelChatView render];
        [self.debugView render];
    }
    self.bodyScrollView.contentSize = CGSizeMake(CGRectGetWidth(self.bounds), contentH);
}

- (void)handleTabChanged:(UISegmentedControl *)sender {
    [self showTabIndex:sender.selectedSegmentIndex];
}

- (UIView *)makeCardWithFrame:(CGRect)frame {
    UIView *card = [[UIView alloc] initWithFrame:frame];
    card.layer.cornerRadius = 10.0;
    card.layer.borderWidth = 1.0;
    [self.cardViews addObject:card];
    return card;
}

- (UILabel *)addRow:(NSString *)prefix atY:(CGFloat)y cardW:(CGFloat)cardW inParent:(UIView *)parent {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, y, cardW - 24.0, 22.0)];
    lbl.text = prefix;
    lbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightRegular];
    [self.primaryLabels addObject:lbl];
    [parent addSubview:lbl];
    return lbl;
}

- (UIButton *)makeHeaderButtonWithTitle:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightBold];
    btn.layer.cornerRadius = 6.0;
    btn.layer.borderWidth = 1.0;
    return btn;
}

- (UIButton *)makeActionButton:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightSemibold];
    btn.layer.cornerRadius = 8.0;
    btn.layer.borderWidth = 1.0;
    [self.actionButtons addObject:btn];
    return btn;
}

- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
                   settings:(AdsControlSettings *)settings
                     logger:(AdsDiagnosticLogger *)logger
                  runtimeOk:(BOOL)runtimeOk {
    self.versionValue.text = @"Version: AdsControl 1.0.0 (ARM64)";
    self.initializationValue.text = @"Initialization: Active (UIKit Overlay)";
    self.runtimeValue.text = runtimeOk ? @"Runtime: Attached to KeyWindow" : @"Runtime: Pending Window";
    self.connectionValue.text = [NSString stringWithFormat:@"Connection: %@",
                                 entitlement.lastErrorCode == AdsEntitlementErrorOffline ? @"Offline" : @"Network Checked"];
    self.lastCheckValue.text = [NSString stringWithFormat:@"Last Check: %@", presenter.lastUpdatedString];
    self.diagSummaryValue.text = [NSString stringWithFormat:@"Diagnostics: %lu events", (unsigned long)[logger entryCount]];

    self.launcherToggleSwitch.on = settings.launcherVisible;
    CGFloat sz = settings.launcherSize;
    self.sizeControl.selectedSegmentIndex = (sz <= 45.0) ? 0 : (sz >= 53.0 ? 2 : 1);
    self.opacitySlider.value = (float)settings.menuOpacity;
    self.opacityValueLabel.text = [NSString stringWithFormat:@"Menu Opacity: %.0f%%", settings.menuOpacity * 100.0];
    self.themeControl.selectedSegmentIndex = settings.isDarkTheme ? 0 : 1;
    self.targetOpacity = settings.menuOpacity;
    if (self.superview) {
        self.alpha = self.targetOpacity;
    }

    self.adsControlSwitch.on = settings.adsControlEnabled;
    NSString *stateStr = [presenter labelForEntitlementState:entitlement.currentState];
    self.entitlementLabel.text = [NSString stringWithFormat:@"Official RemoveAds: %@ (Module: %@)",
                                  stateStr, settings.adsControlEnabled ? @"ON" : @"OFF"];
    self.adsTestStatusLabel.text = entitlement.testStatusText;
    self.detailLabel.text = [NSString stringWithFormat:@"%@\n%@", entitlement.verificationDetail, entitlement.errorReasonText];
    self.refreshButton.enabled = !entitlement.isChecking;
    self.refreshButton.alpha = entitlement.isChecking ? 0.55 : 1.0;

    self.logsTextView.text = [logger formattedLogs];
    [self.hiddenRolesView render];
    [self.miscView render];
    [self.multiChannelChatView render];
    [self.debugView render];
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
        weakSelf.alpha = weakSelf.targetOpacity;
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
    if ([touch.view isKindOfClass:[UIControl class]] || [touch.view isKindOfClass:[UITextField class]]) {
        return NO;
    }
    if ([self.hiddenRolesView containsTableView:touch.view]) {
        return NO;
    }
    return YES;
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
- (void)handleResetSettings { if (self.onResetSettingsTapped) self.onResetSettingsTapped(); }
- (void)handleAdsControlSwitchChanged:(UISwitch *)sender {
    if (self.onAdsControlToggleChanged) self.onAdsControlToggleChanged(sender.isOn);
}
- (void)handleClearLogs {
    self.clipboardFeedbackLabel.text = @"Logs cleared";
    if (self.onClearLogsTapped) self.onClearLogsTapped();
}
- (void)handleCopyLogs {
    [UIPasteboard generalPasteboard].string = self.logsTextView.text ?: @"";
    self.clipboardFeedbackLabel.text = @"Copied diagnostics to clipboard";
}
- (void)handleToggleChanged:(UISwitch *)sender {
    if (self.onLauncherToggleChanged) self.onLauncherToggleChanged(sender.isOn);
}
- (void)handleSizeChanged:(UISegmentedControl *)sender {
    CGFloat sizes[] = {44.0, 48.0, 56.0};
    NSInteger i = sender.selectedSegmentIndex;
    if (i >= 0 && i < 3 && self.onLauncherSizeChanged) {
        self.onLauncherSizeChanged(sizes[i]);
    }
}
- (void)handleThemeChanged:(UISegmentedControl *)sender {
    BOOL isDark = (sender.selectedSegmentIndex == 0);
    if (self.onThemeChanged) self.onThemeChanged(isDark);
}
- (void)handleOpacityChanged:(UISlider *)sender {
    self.targetOpacity = sender.value;
    self.alpha = sender.value;
    self.opacityValueLabel.text = [NSString stringWithFormat:@"Menu Opacity: %.0f%%", sender.value * 100.0];
    if (self.onMenuOpacityChanged) self.onMenuOpacityChanged(sender.value);
}

@end
