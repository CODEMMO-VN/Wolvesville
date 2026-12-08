#import "AdsControlPanel.h"
#import "AdsOverlayTheme.h"
#import "AdsStatusPresenter.h"
#import "AdsFloatingPositionStore.h"
#import "AdsDiagnosticLogger.h"
#import "HiddenRolesManager.h"
#import "AdsLogoData.h"

@interface AdsControlPanel () <UIGestureRecognizerDelegate, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>
@property (nonatomic, assign) CGFloat targetOpacity;
@property (nonatomic, strong) UISegmentedControl *tabControl;
@property (nonatomic, strong) UIScrollView *bodyScrollView;
@property (nonatomic, strong) UIView *dashboardPage;
@property (nonatomic, strong) UIView *settingsPage;
@property (nonatomic, strong) UIView *adsPage;
@property (nonatomic, strong) UIView *logsPage;
@property (nonatomic, strong) UIView *testPage;

// Dashboard labels
@property (nonatomic, strong) UILabel *versionValue;
@property (nonatomic, strong) UILabel *initializationValue;
@property (nonatomic, strong) UILabel *runtimeValue;
@property (nonatomic, strong) UILabel *connectionValue;
@property (nonatomic, strong) UILabel *lastCheckValue;
@property (nonatomic, strong) UILabel *diagSummaryValue;

// Settings controls
@property (nonatomic, strong) UISwitch *launcherToggleSwitch;
@property (nonatomic, strong) UISegmentedControl *sizeControl;
@property (nonatomic, strong) UISlider *opacitySlider;
@property (nonatomic, strong) UILabel *opacityValueLabel;

// Ads Status controls
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, strong) UILabel *entitlementLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UIButton *refreshButton;

// Diagnostics controls
@property (nonatomic, strong) UITextView *logsTextView;
@property (nonatomic, strong) UILabel *clipboardFeedbackLabel;

// TEST (Hidden Roles) controls
@property (nonatomic, strong) UILabel *testSessionLabel;
@property (nonatomic, strong) UILabel *testSourceLabel;
@property (nonatomic, strong) UILabel *testPlayersLabel;
@property (nonatomic, strong) UILabel *testDiagLabel;
@property (nonatomic, strong) UITextField *testSearchField;
@property (nonatomic, strong) UITableView *testPlayerTable;
@property (nonatomic, strong) UILabel *testEmptyLabel;
@property (nonatomic, strong) UITextView *testDetailTextView;
@property (nonatomic, strong) UILabel *testExportFeedbackLabel;
@property (nonatomic, strong) UIButton *testRefreshButton;
@property (nonatomic, strong) NSArray<HiddenRolePlayerRecord *> *testVisibleRecords;
@property (nonatomic, strong) HiddenRolesPresenter *testPresenter;

@property (nonatomic, assign) CGPoint dragStartCenter;
- (void)buildLayoutWithWidth:(CGFloat)width height:(CGFloat)height;
- (void)buildDashboardPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad;
- (void)buildSettingsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad;
- (void)buildAdsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad;
- (void)buildLogsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad;
- (void)buildTestPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad;
- (void)showTabIndex:(NSInteger)idx;
- (UIView *)makeCardWithFrame:(CGRect)frame;
- (UILabel *)addRow:(NSString *)prefix atY:(CGFloat)y cardW:(CGFloat)cardW inParent:(UIView *)parent;
- (UIButton *)makeHeaderButtonWithTitle:(NSString *)title frame:(CGRect)frame;
- (UIButton *)makeActionButton:(NSString *)title accent:(UIColor *)accent frame:(CGRect)frame;
@end

@implementation AdsControlPanel

- (instancetype)initWithContainerBounds:(CGRect)bounds opacity:(CGFloat)opacity {
    CGFloat width = MIN(304.0, MAX(240.0, CGRectGetWidth(bounds) - 24.0));
    CGFloat height = MIN(336.0, MAX(220.0, CGRectGetHeight(bounds) - 24.0));
    self = [super initWithFrame:CGRectMake(0, 0, width, height)];
    if (self) {
        _targetOpacity = MIN(MAX(opacity, 0.75), 1.0);
        self.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
        self.layer.cornerRadius = 14.0;
        self.layer.borderWidth = 1.0;
        self.layer.borderColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.55].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.60f;
        self.layer.shadowRadius = 14.0;
        self.layer.shadowOffset = CGSizeMake(0, 6);
        self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:14.0].CGPath;

        [self buildLayoutWithWidth:width height:height];
    }
    return self;
}

- (void)buildLayoutWithWidth:(CGFloat)width height:(CGFloat)height {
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

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(44.0, 11.0, width - 114.0, 20.0)];
    title.text = @"ADS CONTROL";
    title.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
    title.textColor = [AdsOverlayTheme accentCyanColor];
    [header addSubview:title];

    UIButton *minBtn = [self makeHeaderButtonWithTitle:@"_" frame:CGRectMake(width - 62.0, 8.0, 26.0, 26.0)];
    [minBtn addTarget:self action:@selector(handleMinimize) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:minBtn];

    UIButton *closeBtn = [self makeHeaderButtonWithTitle:@"X" frame:CGRectMake(width - 32.0, 8.0, 26.0, 26.0)];
    [closeBtn addTarget:self action:@selector(handleClose) forControlEvents:UIControlEventTouchUpInside];
    [header addSubview:closeBtn];

    _tabControl = [[UISegmentedControl alloc] initWithItems:@[@"Dash", @"Set", @"Ads", @"Logs", @"TEST"]];
    _tabControl.frame = CGRectMake(12.0, 44.0, width - 24.0, 28.0);
    _tabControl.selectedSegmentIndex = 0;
    _tabControl.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    if (@available(iOS 13.0, *)) {
        _tabControl.selectedSegmentTintColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.24];
    }
    [_tabControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textSecondaryColor], NSFontAttributeName: [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]} forState:UIControlStateNormal];
    [_tabControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme accentCyanColor], NSFontAttributeName: [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold]} forState:UIControlStateSelected];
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
    [self buildTestPageWithWidth:width cardW:cardW pad:pad];
    [self showTabIndex:0];
}

- (void)buildDashboardPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _dashboardPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 236.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 212.0)];
    [_dashboardPage addSubview:card];

    CGFloat y = 10.0;
    _versionValue = [self addRow:@"Version:" atY:y cardW:cardW inParent:card]; y += 30.0;
    _initializationValue = [self addRow:@"Initialization:" atY:y cardW:cardW inParent:card]; y += 30.0;
    _runtimeValue = [self addRow:@"Runtime:" atY:y cardW:cardW inParent:card]; y += 30.0;
    _connectionValue = [self addRow:@"Connection:" atY:y cardW:cardW inParent:card]; y += 30.0;
    _lastCheckValue = [self addRow:@"Last Check:" atY:y cardW:cardW inParent:card]; y += 30.0;
    _diagSummaryValue = [self addRow:@"Diagnostics:" atY:y cardW:cardW inParent:card];
    [_bodyScrollView addSubview:_dashboardPage];
}

- (void)buildSettingsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _settingsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 236.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 212.0)];
    [_settingsPage addSubview:card];

    UILabel *visLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 12.0, cardW - 80.0, 22.0)];
    visLbl.text = @"Show Floating Launcher";
    visLbl.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightMedium];
    visLbl.textColor = [AdsOverlayTheme textPrimaryColor];
    [card addSubview:visLbl];

    _launcherToggleSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _launcherToggleSwitch.onTintColor = [AdsOverlayTheme accentCyanColor];
    _launcherToggleSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _launcherToggleSwitch.center = CGPointMake(cardW - 34.0, 23.0);
    [_launcherToggleSwitch addTarget:self action:@selector(handleToggleChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_launcherToggleSwitch];

    UILabel *sizeLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 48.0, cardW - 24.0, 18.0)];
    sizeLbl.text = @"Launcher Size";
    sizeLbl.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
    sizeLbl.textColor = [AdsOverlayTheme textSecondaryColor];
    [card addSubview:sizeLbl];

    _sizeControl = [[UISegmentedControl alloc] initWithItems:@[@"44pt", @"48pt", @"56pt"]];
    _sizeControl.frame = CGRectMake(12.0, 70.0, cardW - 24.0, 28.0);
    [_sizeControl addTarget:self action:@selector(handleSizeChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_sizeControl];

    _opacityValueLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 110.0, cardW - 24.0, 18.0)];
    _opacityValueLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
    _opacityValueLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    [card addSubview:_opacityValueLabel];

    _opacitySlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 130.0, cardW - 24.0, 26.0)];
    _opacitySlider.minimumValue = 0.75f;
    _opacitySlider.maximumValue = 1.00f;
    _opacitySlider.minimumTrackTintColor = [AdsOverlayTheme accentCyanColor];
    [_opacitySlider addTarget:self action:@selector(handleOpacityChanged:) forControlEvents:UIControlEventValueChanged];
    [card addSubview:_opacitySlider];

    UIButton *resetBtn = [self makeActionButton:@"Reset Defaults" accent:[AdsOverlayTheme accentGoldColor] frame:CGRectMake(12.0, 168.0, cardW - 24.0, 32.0)];
    [resetBtn addTarget:self action:@selector(handleResetSettings) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:resetBtn];
    [_bodyScrollView addSubview:_settingsPage];
}

- (void)buildAdsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _adsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 236.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 212.0)];
    [_adsPage addSubview:card];

    _statusDot = [[UIView alloc] initWithFrame:CGRectMake(12.0, 17.0, 8.0, 8.0)];
    _statusDot.layer.cornerRadius = 4.0;
    [card addSubview:_statusDot];

    _entitlementLabel = [[UILabel alloc] initWithFrame:CGRectMake(26.0, 12.0, cardW - 38.0, 18.0)];
    _entitlementLabel.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    _entitlementLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    [card addSubview:_entitlementLabel];

    _detailLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 38.0, cardW - 24.0, 36.0)];
    _detailLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    _detailLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    _detailLabel.numberOfLines = 2;
    [card addSubview:_detailLabel];

    _refreshButton = [self makeActionButton:@"Refresh Status" accent:[AdsOverlayTheme accentCyanColor] frame:CGRectMake(12.0, 120.0, cardW - 24.0, 34.0)];
    [_refreshButton addTarget:self action:@selector(handleRefresh) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:_refreshButton];

    UIButton *buyBtn = [self makeActionButton:@"Official Remove Ads Info" accent:[AdsOverlayTheme accentGoldColor] frame:CGRectMake(12.0, 164.0, cardW - 24.0, 34.0)];
    [buyBtn addTarget:self action:@selector(handleOpenPurchase) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:buyBtn];
    [_bodyScrollView addSubview:_adsPage];
}

- (void)buildLogsPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _logsPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 236.0)];
    UIView *card = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 212.0)];
    [_logsPage addSubview:card];

    _logsTextView = [[UITextView alloc] initWithFrame:CGRectMake(8.0, 8.0, cardW - 16.0, 146.0)];
    _logsTextView.editable = NO;
    _logsTextView.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    _logsTextView.textColor = [AdsOverlayTheme textSecondaryColor];
    _logsTextView.font = [UIFont fontWithName:@"Menlo" size:10.0] ?: [UIFont systemFontOfSize:10.0];
    _logsTextView.layer.cornerRadius = 6.0;
    [card addSubview:_logsTextView];

    CGFloat btnW = (cardW - 32.0) * 0.5;
    UIButton *copyBtn = [self makeActionButton:@"Copy Logs" accent:[AdsOverlayTheme accentCyanColor] frame:CGRectMake(10.0, 162.0, btnW, 30.0)];
    [copyBtn addTarget:self action:@selector(handleCopyLogs) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:copyBtn];

    UIButton *clearBtn = [self makeActionButton:@"Clear Logs" accent:[AdsOverlayTheme accentGoldColor] frame:CGRectMake(22.0 + btnW, 162.0, btnW, 30.0)];
    [clearBtn addTarget:self action:@selector(handleClearLogs) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:clearBtn];

    _clipboardFeedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(10.0, 194.0, cardW - 20.0, 14.0)];
    _clipboardFeedbackLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightMedium];
    _clipboardFeedbackLabel.textColor = [AdsOverlayTheme accentCyanColor];
    _clipboardFeedbackLabel.textAlignment = NSTextAlignmentCenter;
    [card addSubview:_clipboardFeedbackLabel];
    [_bodyScrollView addSubview:_logsPage];
}

- (void)buildTestPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _testPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 404.0)];
    _testVisibleRecords = @[];
    _testPresenter = [[HiddenRolesPresenter alloc] init];

    UIView *dashCard = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 114.0)];
    [_testPage addSubview:dashCard];

    CGFloat y = 8.0;
    UILabel *hdr = [self addRow:@"HIDDEN ROLES DASHBOARD" atY:y cardW:cardW inParent:dashCard];
    hdr.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];
    hdr.textColor = [AdsOverlayTheme accentGoldColor];
    y += 20.0;

    _testSessionLabel = [self addRow:@"Session:" atY:y cardW:cardW inParent:dashCard]; y += 20.0;
    _testSourceLabel = [self addRow:@"Source:" atY:y cardW:cardW inParent:dashCard]; y += 20.0;
    _testPlayersLabel = [self addRow:@"Players:" atY:y cardW:cardW inParent:dashCard]; y += 20.0;
    _testDiagLabel = [self addRow:@"Diagnostics:" atY:y cardW:cardW inParent:dashCard];
    _testDiagLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightRegular];
    _testDiagLabel.textColor = [AdsOverlayTheme textSecondaryColor];

    UIView *listCard = [self makeCardWithFrame:CGRectMake(pad, 124.0, cardW, 146.0)];
    [_testPage addSubview:listCard];

    _testSearchField = [[UITextField alloc] initWithFrame:CGRectMake(10.0, 8.0, cardW - 20.0, 26.0)];
    _testSearchField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    _testSearchField.textColor = [AdsOverlayTheme textPrimaryColor];
    _testSearchField.font = [UIFont systemFontOfSize:11.0];
    _testSearchField.layer.cornerRadius = 6.0;
    _testSearchField.layer.borderWidth = 0.8;
    _testSearchField.layer.borderColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.25].CGColor;
    _testSearchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@" Search player, role, or ID..."
                                                                            attributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textSecondaryColor]}];
    _testSearchField.returnKeyType = UIReturnKeyDone;
    _testSearchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    _testSearchField.delegate = self;
    [_testSearchField addTarget:self action:@selector(handleTestSearchEdited:) forControlEvents:UIControlEventEditingChanged];
    [listCard addSubview:_testSearchField];

    _testPlayerTable = [[UITableView alloc] initWithFrame:CGRectMake(10.0, 40.0, cardW - 20.0, 98.0) style:UITableViewStylePlain];
    _testPlayerTable.backgroundColor = [UIColor clearColor];
    _testPlayerTable.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    _testPlayerTable.dataSource = self;
    _testPlayerTable.delegate = self;
    _testPlayerTable.rowHeight = 36.0;
    [listCard addSubview:_testPlayerTable];

    _testEmptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 56.0, cardW - 24.0, 56.0)];
    _testEmptyLabel.text = @"No authorized role data available.\nRoles remain Unknown.";
    _testEmptyLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    _testEmptyLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    _testEmptyLabel.textAlignment = NSTextAlignmentCenter;
    _testEmptyLabel.numberOfLines = 3;
    [listCard addSubview:_testEmptyLabel];

    UIView *detailCard = [self makeCardWithFrame:CGRectMake(pad, 276.0, cardW, 122.0)];
    [_testPage addSubview:detailCard];

    _testDetailTextView = [[UITextView alloc] initWithFrame:CGRectMake(8.0, 6.0, cardW - 16.0, 64.0)];
    _testDetailTextView.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.25];
    _testDetailTextView.textColor = [AdsOverlayTheme textPrimaryColor];
    _testDetailTextView.font = [UIFont fontWithName:@"Menlo" size:9.5] ?: [UIFont systemFontOfSize:9.5];
    _testDetailTextView.editable = NO;
    _testDetailTextView.layer.cornerRadius = 6.0;
    [detailCard addSubview:_testDetailTextView];

    CGFloat btnW = (cardW - 32.0) / 3.0;
    _testRefreshButton = [self makeActionButton:@"Refresh"
                                         accent:[AdsOverlayTheme accentCyanColor]
                                          frame:CGRectMake(10.0, 76.0, btnW, 28.0)];
    _testRefreshButton.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [_testRefreshButton addTarget:self action:@selector(handleTestRefresh) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:_testRefreshButton];

    UIButton *clearBtn = [self makeActionButton:@"Clear"
                                         accent:[AdsOverlayTheme accentGoldColor]
                                          frame:CGRectMake(16.0 + btnW, 76.0, btnW, 28.0)];
    clearBtn.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [clearBtn addTarget:self action:@selector(handleTestClear) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:clearBtn];

    UIButton *exportBtn = [self makeActionButton:@"Export"
                                          accent:[AdsOverlayTheme statusActiveColor]
                                           frame:CGRectMake(22.0 + btnW * 2.0, 76.0, btnW, 28.0)];
    exportBtn.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [exportBtn addTarget:self action:@selector(handleTestExport) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:exportBtn];

    _testExportFeedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(10.0, 106.0, cardW - 20.0, 13.0)];
    _testExportFeedbackLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightMedium];
    _testExportFeedbackLabel.textColor = [AdsOverlayTheme accentCyanColor];
    _testExportFeedbackLabel.textAlignment = NSTextAlignmentCenter;
    [detailCard addSubview:_testExportFeedbackLabel];

    [_bodyScrollView addSubview:_testPage];
}

- (void)showTabIndex:(NSInteger)idx {
    self.dashboardPage.hidden = (idx != 0);
    self.settingsPage.hidden = (idx != 1);
    self.adsPage.hidden = (idx != 2);
    self.logsPage.hidden = (idx != 3);
    self.testPage.hidden = (idx != 4);
    CGFloat contentH = (idx == 4) ? 404.0 : 236.0;
    self.bodyScrollView.contentSize = CGSizeMake(CGRectGetWidth(self.bounds), contentH);
}

- (void)handleTabChanged:(UISegmentedControl *)sender {
    [self showTabIndex:sender.selectedSegmentIndex];
}

- (UIView *)makeCardWithFrame:(CGRect)frame {
    UIView *card = [[UIView alloc] initWithFrame:frame];
    card.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    card.layer.cornerRadius = 10.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.20].CGColor;
    return card;
}

- (UILabel *)addRow:(NSString *)prefix atY:(CGFloat)y cardW:(CGFloat)cardW inParent:(UIView *)parent {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, y, cardW - 24.0, 22.0)];
    lbl.text = prefix;
    lbl.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    lbl.textColor = [AdsOverlayTheme textPrimaryColor];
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
    btn.titleLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];
    return btn;
}

- (UIButton *)makeActionButton:(NSString *)title accent:(UIColor *)accent frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    btn.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    btn.layer.cornerRadius = 8.0;
    btn.layer.borderWidth = 1.0;
    btn.layer.borderColor = [accent colorWithAlphaComponent:0.55].CGColor;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:accent forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
    return btn;
}

- (void)renderWithPresenter:(AdsStatusPresenter *)presenter
         entitlementService:(AdsEntitlementService *)entitlement
                   settings:(AdsControlSettings *)settings
                     logger:(AdsDiagnosticLogger *)logger
         hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
                  runtimeOk:(BOOL)runtimeOk {
    self.versionValue.text = @"Version: AdsControl 1.0.0 (ARM64)";
    self.initializationValue.text = @"Initialization: Active (UIKit Overlay)";
    self.runtimeValue.text = runtimeOk ? @"Runtime: Attached to KeyWindow" : @"Runtime: Pending Window";
    self.connectionValue.text = [NSString stringWithFormat:@"Connection: %@",
                                 entitlement.lastErrorCode == AdsEntitlementErrorOffline ? @"Offline" : @"Checked / Reachable"];
    self.lastCheckValue.text = [NSString stringWithFormat:@"Last Check: %@", presenter.lastUpdatedString];
    self.diagSummaryValue.text = [NSString stringWithFormat:@"Diagnostics: %lu events", (unsigned long)[logger entryCount]];

    self.launcherToggleSwitch.on = settings.launcherVisible;
    CGFloat sz = settings.launcherSize;
    self.sizeControl.selectedSegmentIndex = (sz <= 45.0) ? 0 : (sz >= 53.0 ? 2 : 1);
    self.opacitySlider.value = (float)settings.menuOpacity;
    self.opacityValueLabel.text = [NSString stringWithFormat:@"Menu Opacity: %.0f%%", settings.menuOpacity * 100.0];
    self.targetOpacity = settings.menuOpacity;
    if (self.superview) {
        self.alpha = self.targetOpacity;
    }

    NSString *stateStr = [presenter labelForEntitlementState:entitlement.currentState];
    self.entitlementLabel.text = [NSString stringWithFormat:@"Remove Ads: %@", stateStr];
    self.detailLabel.text = entitlement.verificationDetail;
    self.refreshButton.enabled = !entitlement.isChecking;
    self.refreshButton.alpha = entitlement.isChecking ? 0.55 : 1.0;

    switch (entitlement.currentState) {
        case AdsEntitlementStateActive: self.statusDot.backgroundColor = [AdsOverlayTheme statusActiveColor]; break;
        case AdsEntitlementStateInactive: self.statusDot.backgroundColor = [AdsOverlayTheme statusInactiveColor]; break;
        case AdsEntitlementStateChecking: self.statusDot.backgroundColor = [AdsOverlayTheme accentCyanColor]; break;
        default: self.statusDot.backgroundColor = [AdsOverlayTheme statusUnavailableColor]; break;
    }

    self.logsTextView.text = [logger formattedLogs];

    HiddenRolesDashboardViewModel *vm = [hiddenRolesManager currentDashboard];
    self.testSessionLabel.text = [NSString stringWithFormat:@"Session: %@ | Match: %@ (%@)",
                                  vm.sessionStatusText, vm.matchIdText, vm.matchStateText];
    self.testSourceLabel.text = [NSString stringWithFormat:@"Source: %@ | Updated: %@",
                                 vm.dataSourceStatusText, vm.lastUpdatedText];
    self.testPlayersLabel.text = [NSString stringWithFormat:@"Players: %@ (Verified: %@, Unknown: %@)",
                                  vm.playerCountText, vm.verifiedCountText, vm.unknownCountText];
    self.testDiagLabel.text = vm.diagnosticsSummaryText;

    self.testVisibleRecords = [hiddenRolesManager visibleRecords];
    self.testEmptyLabel.hidden = (self.testVisibleRecords.count > 0);
    [self.testPlayerTable reloadData];

    HiddenRolePlayerRecord *selected = [hiddenRolesManager selectedRecord];
    self.testDetailTextView.text = [self.testPresenter formatDetailTextForRecord:selected];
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
    if ([touch.view isDescendantOfView:self.testPlayerTable]) {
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
- (void)handleOpenPurchase { if (self.onOpenPurchaseTapped) self.onOpenPurchaseTapped(); }
- (void)handleResetSettings { if (self.onResetSettingsTapped) self.onResetSettingsTapped(); }
- (void)handleTestRefresh { if (self.onTestRefreshTapped) self.onTestRefreshTapped(); }
- (void)handleTestClear {
    self.testSearchField.text = @"";
    self.testExportFeedbackLabel.text = @"Test session cleared";
    if (self.onTestClearTapped) self.onTestClearTapped();
}
- (void)handleTestExport {
    self.testExportFeedbackLabel.text = @"Exported report to clipboard";
    if (self.onTestExportTapped) self.onTestExportTapped();
}
- (void)handleTestSearchEdited:(UITextField *)sender {
    if (self.onTestSearchChanged) self.onTestSearchChanged(sender.text ?: @"");
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

#pragma mark - UITableViewDataSource & UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.testVisibleRecords.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"HiddenRoleCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.backgroundColor = [UIColor clearColor];
        cell.textLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold];
        cell.textLabel.textColor = [AdsOverlayTheme textPrimaryColor];
        cell.detailTextLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
        cell.detailTextLabel.textColor = [AdsOverlayTheme textSecondaryColor];
        UIView *sel = [[UIView alloc] init];
        sel.backgroundColor = [[AdsOverlayTheme accentCyanColor] colorWithAlphaComponent:0.18];
        cell.selectedBackgroundView = sel;
    }
    HiddenRolePlayerRecord *record = self.testVisibleRecords[(NSUInteger)indexPath.row];
    cell.textLabel.text = [self.testPresenter formatRowTitleForRecord:record];
    cell.detailTextLabel.text = [self.testPresenter formatRowSubtitleForRecord:record];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    HiddenRolePlayerRecord *record = self.testVisibleRecords[(NSUInteger)indexPath.row];
    if (self.onTestPlayerSelected && record.playerId.length > 0) {
        self.onTestPlayerSelected(record.playerId);
    }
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
- (void)handleOpacityChanged:(UISlider *)sender {
    self.targetOpacity = sender.value;
    self.alpha = sender.value;
    self.opacityValueLabel.text = [NSString stringWithFormat:@"Menu Opacity: %.0f%%", sender.value * 100.0];
    if (self.onMenuOpacityChanged) self.onMenuOpacityChanged(sender.value);
}

@end
