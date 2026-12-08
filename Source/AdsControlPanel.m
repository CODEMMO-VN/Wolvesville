#import "AdsControlPanel.h"
#import "AdsOverlayTheme.h"
#import "AdsStatusPresenter.h"
#import "AdsFloatingPositionStore.h"
#import "AdsDiagnosticLogger.h"
#import "HiddenRolesManager.h"
#import "MiscTestController.h"
#import "AdsLogoData.h"

@interface AdsControlPanel () <UIGestureRecognizerDelegate, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>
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

// TEST (Hidden Roles)
@property (nonatomic, strong) UISwitch *showRolesSwitch;
@property (nonatomic, strong) UILabel *testSessionLabel;
@property (nonatomic, strong) UILabel *testSourceLabel;
@property (nonatomic, strong) UILabel *testPlayersLabel;
@property (nonatomic, strong) UITextField *testSearchField;
@property (nonatomic, strong) UITableView *testPlayerTable;
@property (nonatomic, strong) UILabel *testEmptyLabel;
@property (nonatomic, strong) UITextView *testDetailTextView;
@property (nonatomic, strong) UILabel *testExportFeedbackLabel;
@property (nonatomic, strong) UIButton *testRefreshButton;
@property (nonatomic, strong) NSArray<HiddenRolePlayerRecord *> *testVisibleRecords;
@property (nonatomic, strong) HiddenRolesPresenter *testPresenter;

// MISC controls inside TEST tab
@property (nonatomic, strong) UISwitch *miscVoiceDeadSwitch;
@property (nonatomic, strong) UISwitch *miscVoiceMutedSwitch;
@property (nonatomic, strong) UILabel *miscIdxToLabel;
@property (nonatomic, strong) UISlider *miscIdxToSlider;
@property (nonatomic, strong) UISwitch *miscSpamThrowSwitch;
@property (nonatomic, strong) UILabel *miscStatusLabel;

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
- (UIButton *)makeActionButton:(NSString *)title frame:(CGRect)frame;
- (void)styleSwitch:(UISwitch *)sw;
- (void)styleSegmented:(UISegmentedControl *)seg;
@end

@implementation AdsControlPanel

- (instancetype)initWithContainerBounds:(CGRect)bounds opacity:(CGFloat)opacity {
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

        [self buildLayoutWithWidth:width height:height];
        [self applyTheme];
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

    _titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(44.0, 11.0, width - 114.0, 20.0)];
    _titleLabel.text = @"ADS CONTROL";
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
    [self buildTestPageWithWidth:width cardW:cardW pad:pad];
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

- (void)buildTestPageWithWidth:(CGFloat)width cardW:(CGFloat)cardW pad:(CGFloat)pad {
    _testPage = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 622.0)];
    _testVisibleRecords = @[];
    _testPresenter = [[HiddenRolesPresenter alloc] init];

    UIView *dashCard = [self makeCardWithFrame:CGRectMake(pad, 4.0, cardW, 118.0)];
    [_testPage addSubview:dashCard];

    UILabel *toggleLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 80.0, 22.0)];
    toggleLbl.text = @"SHOW ALL PLAYER ROLES";
    toggleLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];
    [self.primaryLabels addObject:toggleLbl];
    [dashCard addSubview:toggleLbl];

    _showRolesSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _showRolesSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _showRolesSwitch.center = CGPointMake(cardW - 34.0, 21.0);
    [_showRolesSwitch addTarget:self action:@selector(handleShowRolesSwitchChanged:) forControlEvents:UIControlEventValueChanged];
    [dashCard addSubview:_showRolesSwitch];

    _testSessionLabel = [self addRow:@"Match:" atY:38.0 cardW:cardW inParent:dashCard];
    _testSourceLabel = [self addRow:@"Source:" atY:62.0 cardW:cardW inParent:dashCard];
    _testPlayersLabel = [self addRow:@"Players:" atY:86.0 cardW:cardW inParent:dashCard];

    UIView *listCard = [self makeCardWithFrame:CGRectMake(pad, 128.0, cardW, 152.0)];
    [_testPage addSubview:listCard];

    _testSearchField = [[UITextField alloc] initWithFrame:CGRectMake(10.0, 8.0, cardW - 20.0, 28.0)];
    _testSearchField.font = [UIFont systemFontOfSize:11.0];
    _testSearchField.layer.cornerRadius = 6.0;
    _testSearchField.layer.borderWidth = 0.8;
    _testSearchField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8.0, 28.0)];
    _testSearchField.leftViewMode = UITextFieldViewModeAlways;
    _testSearchField.returnKeyType = UIReturnKeyDone;
    _testSearchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    _testSearchField.delegate = self;
    [_testSearchField addTarget:self action:@selector(handleTestSearchEdited:) forControlEvents:UIControlEventEditingChanged];
    [listCard addSubview:_testSearchField];

    _testPlayerTable = [[UITableView alloc] initWithFrame:CGRectMake(10.0, 42.0, cardW - 20.0, 102.0) style:UITableViewStylePlain];
    _testPlayerTable.backgroundColor = [UIColor clearColor];
    _testPlayerTable.dataSource = self;
    _testPlayerTable.delegate = self;
    _testPlayerTable.rowHeight = 36.0;
    [listCard addSubview:_testPlayerTable];

    _testEmptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 56.0, cardW - 24.0, 66.0)];
    _testEmptyLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    _testEmptyLabel.textAlignment = NSTextAlignmentCenter;
    _testEmptyLabel.numberOfLines = 3;
    [self.secondaryLabels addObject:_testEmptyLabel];
    [listCard addSubview:_testEmptyLabel];

    UIView *detailCard = [self makeCardWithFrame:CGRectMake(pad, 286.0, cardW, 130.0)];
    [_testPage addSubview:detailCard];

    _testDetailTextView = [[UITextView alloc] initWithFrame:CGRectMake(8.0, 8.0, cardW - 16.0, 68.0)];
    _testDetailTextView.font = [UIFont fontWithName:@"Menlo" size:9.5] ?: [UIFont systemFontOfSize:9.5];
    _testDetailTextView.editable = NO;
    _testDetailTextView.layer.cornerRadius = 6.0;
    _testDetailTextView.layer.borderWidth = 0.8;
    [detailCard addSubview:_testDetailTextView];

    CGFloat btnW = (cardW - 32.0) / 3.0;
    _testRefreshButton = [self makeActionButton:@"Refresh" frame:CGRectMake(10.0, 82.0, btnW, 28.0)];
    _testRefreshButton.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [_testRefreshButton addTarget:self action:@selector(handleTestRefresh) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:_testRefreshButton];

    UIButton *clearBtn = [self makeActionButton:@"Clear" frame:CGRectMake(16.0 + btnW, 82.0, btnW, 28.0)];
    clearBtn.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [clearBtn addTarget:self action:@selector(handleTestClear) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:clearBtn];

    UIButton *exportBtn = [self makeActionButton:@"Export" frame:CGRectMake(22.0 + btnW * 2.0, 82.0, btnW, 28.0)];
    exportBtn.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    [exportBtn addTarget:self action:@selector(handleTestExport) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:exportBtn];

    _testExportFeedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(10.0, 112.0, cardW - 20.0, 13.0)];
    _testExportFeedbackLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightMedium];
    _testExportFeedbackLabel.textAlignment = NSTextAlignmentCenter;
    [self.secondaryLabels addObject:_testExportFeedbackLabel];
    [detailCard addSubview:_testExportFeedbackLabel];

    UIView *miscCard = [self makeCardWithFrame:CGRectMake(pad, 422.0, cardW, 190.0)];
    [_testPage addSubview:miscCard];

    UILabel *miscHdr = [self addRow:@"MISC (STAGING TEST)" atY:8.0 cardW:cardW inParent:miscCard];
    miscHdr.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];

    UILabel *vdLbl = [self addRow:@"Voice Chat Khi Chet" atY:34.0 cardW:cardW - 60.0 inParent:miscCard];
    vdLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    _miscVoiceDeadSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _miscVoiceDeadSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    _miscVoiceDeadSwitch.center = CGPointMake(cardW - 34.0, 45.0);
    [_miscVoiceDeadSwitch addTarget:self action:@selector(handleMiscVoiceDeadChanged:) forControlEvents:UIControlEventValueChanged];
    [miscCard addSubview:_miscVoiceDeadSwitch];

    UILabel *vmLbl = [self addRow:@"Voice Chat Khi Bi Cam" atY:62.0 cardW:cardW - 60.0 inParent:miscCard];
    vmLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    _miscVoiceMutedSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _miscVoiceMutedSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    _miscVoiceMutedSwitch.center = CGPointMake(cardW - 34.0, 73.0);
    [_miscVoiceMutedSwitch addTarget:self action:@selector(handleMiscVoiceMutedChanged:) forControlEvents:UIControlEventValueChanged];
    [miscCard addSubview:_miscVoiceMutedSwitch];

    _miscIdxToLabel = [self addRow:@"IdxTo: 1" atY:90.0 cardW:cardW inParent:miscCard];
    _miscIdxToLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];

    _miscIdxToSlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 110.0, cardW - 24.0, 22.0)];
    _miscIdxToSlider.minimumValue = 1.0f;
    _miscIdxToSlider.maximumValue = 16.0f;
    [_miscIdxToSlider addTarget:self action:@selector(handleMiscIdxToChanged:) forControlEvents:UIControlEventValueChanged];
    [miscCard addSubview:_miscIdxToSlider];

    UILabel *stLbl = [self addRow:@"Spam Throw Item" atY:136.0 cardW:cardW - 60.0 inParent:miscCard];
    stLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    _miscSpamThrowSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    _miscSpamThrowSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    _miscSpamThrowSwitch.center = CGPointMake(cardW - 34.0, 147.0);
    [_miscSpamThrowSwitch addTarget:self action:@selector(handleMiscSpamThrowChanged:) forControlEvents:UIControlEventValueChanged];
    [miscCard addSubview:_miscSpamThrowSwitch];

    _miscStatusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 162.0, cardW - 24.0, 24.0)];
    _miscStatusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    _miscStatusLabel.numberOfLines = 2;
    [self.secondaryLabels addObject:_miscStatusLabel];
    [miscCard addSubview:_miscStatusLabel];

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
    [self styleSwitch:self.showRolesSwitch];
    [self styleSwitch:self.miscVoiceDeadSwitch];
    [self styleSwitch:self.miscVoiceMutedSwitch];
    [self styleSwitch:self.miscSpamThrowSwitch];

    self.opacitySlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.opacitySlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];
    self.miscIdxToSlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.miscIdxToSlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];

    for (UITextView *tv in @[self.logsTextView, self.testDetailTextView]) {
        tv.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
        tv.textColor = [AdsOverlayTheme textPrimaryColor];
        tv.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    }

    self.testSearchField.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
    self.testSearchField.textColor = [AdsOverlayTheme textPrimaryColor];
    self.testSearchField.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.testSearchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Search player, role, or ID..."
                                                                                attributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textSecondaryColor]}];
    self.testPlayerTable.separatorColor = [AdsOverlayTheme borderColor];
    [self.testPlayerTable reloadData];

    self.miscVoiceDeadSwitch.on = miscController.voiceWhenDeadEnabled;
    self.miscVoiceMutedSwitch.on = miscController.voiceWhenMutedEnabled;
    self.miscIdxToSlider.value = (float)miscController.idxToSeatIndex;
    self.miscIdxToLabel.text = [NSString stringWithFormat:@"IdxTo (seatIdxTo): %ld", (long)miscController.idxToSeatIndex];
    self.miscSpamThrowSwitch.on = miscController.spamThrowEnabled;
    self.miscStatusLabel.text = [NSString stringWithFormat:@"VoiceDead: %@ | VoiceMute: %@ | Throw: %@",
                                 [MiscTestController labelForStatus:miscController.voiceWhenDeadStatus],
                                 [MiscTestController labelForStatus:miscController.voiceWhenMutedStatus],
                                 [MiscTestController labelForStatus:miscController.spamThrowStatus]];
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
    else if (idx == 4) contentH = 622.0;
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
         hiddenRolesManager:(HiddenRolesManager *)hiddenRolesManager
             miscController:(MiscTestController *)miscController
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
    self.entitlementLabel.text = [NSString stringWithFormat:@"Actual Status: %@", stateStr];
    self.adsTestStatusLabel.text = entitlement.testStatusText;
    self.detailLabel.text = [NSString stringWithFormat:@"%@\n%@", entitlement.verificationDetail, entitlement.errorReasonText];
    self.refreshButton.enabled = !entitlement.isChecking;
    self.refreshButton.alpha = entitlement.isChecking ? 0.55 : 1.0;

    self.logsTextView.text = [logger formattedLogs];

    self.showRolesSwitch.on = hiddenRolesManager.showAllPlayerRoles;
    HiddenRolesDashboardViewModel *vm = [hiddenRolesManager currentDashboard];
    self.testSessionLabel.text = [NSString stringWithFormat:@"Match: %@ (%@)", vm.matchIdText, vm.matchStateText];
    self.testSourceLabel.text = [NSString stringWithFormat:@"Source: %@ | %@", vm.dataSourceStatusText, vm.lastUpdatedText];
    if (!hiddenRolesManager.showAllPlayerRoles) {
        self.testPlayersLabel.text = @"Players: Hidden (SHOW ALL OFF)";
        self.testVisibleRecords = @[];
        self.testEmptyLabel.hidden = NO;
        self.testEmptyLabel.text = @"SHOW ALL HIDDEN ROLES is OFF.\nRole table paused & hidden.";
        self.testDetailTextView.text = @"SHOW ALL HIDDEN ROLES is OFF. Turn ON to inspect roles & abilities.";
    } else {
        self.testPlayersLabel.text = [NSString stringWithFormat:@"Players: %@ (Verified: %@, Unknown: %@)",
                                      vm.playerCountText, vm.verifiedCountText, vm.unknownCountText];
        self.testVisibleRecords = [hiddenRolesManager visibleRecords];
        self.testEmptyLabel.hidden = (self.testVisibleRecords.count > 0);
        self.testEmptyLabel.text = @"No authorized role data available.\nRoles remain Unknown.";
        HiddenRolePlayerRecord *selected = [hiddenRolesManager selectedRecord];
        self.testDetailTextView.text = [self.testPresenter formatDetailTextForRecord:selected];
    }
    [self.testPlayerTable reloadData];

    self.miscVoiceDeadSwitch.on = miscController.voiceWhenDeadEnabled;
    self.miscVoiceMutedSwitch.on = miscController.voiceWhenMutedEnabled;
    self.miscIdxToSlider.value = (float)miscController.idxToSeatIndex;
    self.miscIdxToLabel.text = [NSString stringWithFormat:@"IdxTo (seatIdxTo): %ld", (long)miscController.idxToSeatIndex];
    self.miscSpamThrowSwitch.on = miscController.spamThrowEnabled;
    self.miscStatusLabel.text = [NSString stringWithFormat:@"VoiceDead: %@ | VoiceMute: %@ | Throw: %@",
                                 [MiscTestController labelForStatus:miscController.voiceWhenDeadStatus],
                                 [MiscTestController labelForStatus:miscController.voiceWhenMutedStatus],
                                 [MiscTestController labelForStatus:miscController.spamThrowStatus]];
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
- (void)handleResetSettings { if (self.onResetSettingsTapped) self.onResetSettingsTapped(); }
- (void)handleAdsControlSwitchChanged:(UISwitch *)sender {
    if (self.onAdsControlToggleChanged) self.onAdsControlToggleChanged(sender.isOn);
}
- (void)handleShowRolesSwitchChanged:(UISwitch *)sender {
    if (self.onShowAllRolesToggleChanged) self.onShowAllRolesToggleChanged(sender.isOn);
}
- (void)handleMiscVoiceDeadChanged:(UISwitch *)sender {
    if (self.onMiscVoiceDeadChanged) self.onMiscVoiceDeadChanged(sender.isOn);
}
- (void)handleMiscVoiceMutedChanged:(UISwitch *)sender {
    if (self.onMiscVoiceMutedChanged) self.onMiscVoiceMutedChanged(sender.isOn);
}
- (void)handleMiscIdxToChanged:(UISlider *)sender {
    NSInteger rounded = (NSInteger)llroundf(sender.value);
    sender.value = (float)rounded;
    self.miscIdxToLabel.text = [NSString stringWithFormat:@"IdxTo (seatIdxTo): %ld", (long)rounded];
    if (self.onMiscIdxToChanged) self.onMiscIdxToChanged(rounded);
}
- (void)handleMiscSpamThrowChanged:(UISwitch *)sender {
    if (self.onMiscSpamThrowChanged) self.onMiscSpamThrowChanged(sender.isOn);
}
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

#pragma mark - UITableViewDataSource & UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.testVisibleRecords.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"HiddenRoleCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellId];
        cell.backgroundColor = [UIColor clearColor];
        cell.textLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
        cell.detailTextLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightMedium];
        cell.selectedBackgroundView = [[UIView alloc] init];
    }
    cell.textLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    cell.detailTextLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    cell.selectedBackgroundView.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];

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

@end
