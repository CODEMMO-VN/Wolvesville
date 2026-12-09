#import "HiddenRolesSectionView.h"
#import "HiddenRolesManager.h"
#import "ShowAllPlayerRolesController.h"
#import "AdsOverlayTheme.h"

@interface HiddenRolesSectionView () <UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>
@property (nonatomic, strong) HiddenRolesManager *manager;
@property (nonatomic, strong) NSMutableArray<UIView *> *cardViews;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) NSMutableArray<UILabel *> *secondaryLabels;
@property (nonatomic, strong) NSMutableArray<UIButton *> *actionButtons;

@property (nonatomic, strong) UISwitch *showRolesSwitch;
@property (nonatomic, strong) UILabel *sessionLabel;
@property (nonatomic, strong) UILabel *sourceLabel;
@property (nonatomic, strong) UILabel *playersLabel;
@property (nonatomic, strong) UITextField *searchField;
@property (nonatomic, strong) UITableView *playerTable;
@property (nonatomic, strong) UILabel *emptyLabel;
@property (nonatomic, strong) UITextView *detailTextView;
@property (nonatomic, strong) UILabel *exportFeedbackLabel;
@property (nonatomic, strong) UIButton *refreshButton;
@property (nonatomic, strong) NSArray<HiddenRolePlayerRecord *> *visibleRecords;
@property (nonatomic, strong, nullable) NSTimer *liveRefreshTimer;
- (void)handleRefresh;
- (void)stopLiveTimer;
@end

@implementation HiddenRolesSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(HiddenRolesManager *)manager {
    self = [super initWithFrame:frame];
    if (self) {
        _manager = manager;
        _cardViews = [NSMutableArray array];
        _primaryLabels = [NSMutableArray array];
        _secondaryLabels = [NSMutableArray array];
        _actionButtons = [NSMutableArray array];
        _visibleRecords = @[];
        [self buildUIWithCardWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];
    }
    return self;
}

- (UIView *)makeCardWithFrame:(CGRect)frame {
    UIView *card = [[UIView alloc] initWithFrame:frame];
    card.layer.cornerRadius = 10.0;
    card.layer.borderWidth = 1.0;
    [self.cardViews addObject:card];
    [self addSubview:card];
    return card;
}

- (UILabel *)addRow:(NSString *)text atY:(CGFloat)y cardW:(CGFloat)cardW inParent:(UIView *)parent {
    UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, y, cardW - 24.0, 22.0)];
    lbl.text = text;
    lbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightRegular];
    [self.primaryLabels addObject:lbl];
    [parent addSubview:lbl];
    return lbl;
}

- (UIButton *)makeButton:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    btn.layer.cornerRadius = 8.0;
    btn.layer.borderWidth = 1.0;
    [self.actionButtons addObject:btn];
    return btn;
}

- (void)buildUIWithCardWidth:(CGFloat)cardW {
    UIView *dashCard = [self makeCardWithFrame:CGRectMake(0, 0, cardW, 118.0)];
    UILabel *toggleLbl = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 80.0, 22.0)];
    toggleLbl.text = @"SHOW ALL PLAYER ROLES";
    toggleLbl.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightBold];
    [self.primaryLabels addObject:toggleLbl];
    [dashCard addSubview:toggleLbl];

    self.showRolesSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.showRolesSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    self.showRolesSwitch.center = CGPointMake(cardW - 34.0, 21.0);
    [self.showRolesSwitch addTarget:self action:@selector(handleShowRolesChanged:) forControlEvents:UIControlEventValueChanged];
    [dashCard addSubview:self.showRolesSwitch];

    self.sessionLabel = [self addRow:@"Match:" atY:38.0 cardW:cardW inParent:dashCard];
    self.sourceLabel = [self addRow:@"Source:" atY:62.0 cardW:cardW inParent:dashCard];
    self.playersLabel = [self addRow:@"Players:" atY:86.0 cardW:cardW inParent:dashCard];

    UIView *listCard = [self makeCardWithFrame:CGRectMake(0, 124.0, cardW, 152.0)];
    self.searchField = [[UITextField alloc] initWithFrame:CGRectMake(10.0, 8.0, cardW - 20.0, 28.0)];
    self.searchField.font = [UIFont systemFontOfSize:11.0];
    self.searchField.layer.cornerRadius = 6.0;
    self.searchField.layer.borderWidth = 0.8;
    self.searchField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8.0, 28.0)];
    self.searchField.leftViewMode = UITextFieldViewModeAlways;
    self.searchField.returnKeyType = UIReturnKeyDone;
    self.searchField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.searchField.delegate = self;
    [self.searchField addTarget:self action:@selector(handleSearchEdited:) forControlEvents:UIControlEventEditingChanged];
    [listCard addSubview:self.searchField];

    self.playerTable = [[UITableView alloc] initWithFrame:CGRectMake(10.0, 42.0, cardW - 20.0, 102.0) style:UITableViewStylePlain];
    self.playerTable.backgroundColor = [UIColor clearColor];
    self.playerTable.dataSource = self;
    self.playerTable.delegate = self;
    self.playerTable.rowHeight = 36.0;
    [listCard addSubview:self.playerTable];

    self.emptyLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 56.0, cardW - 24.0, 66.0)];
    self.emptyLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    self.emptyLabel.textAlignment = NSTextAlignmentCenter;
    self.emptyLabel.numberOfLines = 3;
    [self.secondaryLabels addObject:self.emptyLabel];
    [listCard addSubview:self.emptyLabel];

    UIView *detailCard = [self makeCardWithFrame:CGRectMake(0, 282.0, cardW, 130.0)];
    self.detailTextView = [[UITextView alloc] initWithFrame:CGRectMake(8.0, 8.0, cardW - 16.0, 68.0)];
    self.detailTextView.font = [UIFont fontWithName:@"Menlo" size:9.5] ?: [UIFont systemFontOfSize:9.5];
    self.detailTextView.editable = NO;
    self.detailTextView.layer.cornerRadius = 6.0;
    self.detailTextView.layer.borderWidth = 0.8;
    [detailCard addSubview:self.detailTextView];

    CGFloat btnW = (cardW - 32.0) / 3.0;
    self.refreshButton = [self makeButton:@"Refresh" frame:CGRectMake(10.0, 82.0, btnW, 28.0)];
    [self.refreshButton addTarget:self action:@selector(handleRefresh) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:self.refreshButton];

    UIButton *clearBtn = [self makeButton:@"Clear" frame:CGRectMake(16.0 + btnW, 82.0, btnW, 28.0)];
    [clearBtn addTarget:self action:@selector(handleClear) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:clearBtn];

    UIButton *exportBtn = [self makeButton:@"Export" frame:CGRectMake(22.0 + btnW * 2.0, 82.0, btnW, 28.0)];
    [exportBtn addTarget:self action:@selector(handleExport) forControlEvents:UIControlEventTouchUpInside];
    [detailCard addSubview:exportBtn];

    self.exportFeedbackLabel = [[UILabel alloc] initWithFrame:CGRectMake(10.0, 112.0, cardW - 20.0, 13.0)];
    self.exportFeedbackLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightMedium];
    self.exportFeedbackLabel.textAlignment = NSTextAlignmentCenter;
    [self.secondaryLabels addObject:self.exportFeedbackLabel];
    [detailCard addSubview:self.exportFeedbackLabel];
}

- (void)applyTheme {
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
    self.showRolesSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.showRolesSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];

    self.detailTextView.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    self.detailTextView.textColor = [AdsOverlayTheme textPrimaryColor];
    self.detailTextView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;

    self.searchField.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
    self.searchField.textColor = [AdsOverlayTheme textPrimaryColor];
    self.searchField.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.searchField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Search player, role, or ID..."
                                                                                attributes:@{NSForegroundColorAttributeName: [AdsOverlayTheme textSecondaryColor]}];
    self.playerTable.separatorColor = [AdsOverlayTheme borderColor];
    [self.playerTable reloadData];
}

- (void)render {
    self.showRolesSwitch.on = self.manager.showAllPlayerRoles;
    HiddenRolesDashboardViewModel *vm = [self.manager currentDashboard];
    self.sessionLabel.text = [NSString stringWithFormat:@"Match: %@ (%@)", vm.matchIdText, vm.matchStateText];
    self.sourceLabel.text = [NSString stringWithFormat:@"Source: %@ | %@", vm.dataSourceStatusText, vm.lastUpdatedText];

    if (!self.manager.showAllPlayerRoles) {
        self.playersLabel.text = @"Players: Hidden (SHOW ALL OFF)";
        self.visibleRecords = @[];
        self.emptyLabel.hidden = NO;
        self.emptyLabel.text = @"SHOW ALL HIDDEN ROLES is OFF.\nRole table paused & hidden.";
        self.detailTextView.text = @"SHOW ALL HIDDEN ROLES is OFF. Turn ON to inspect roles & abilities.";
    } else {
        NSUInteger cardCount = [ShowAllPlayerRolesController sharedController].activeCardIndicatorCount;
        self.playersLabel.text = [NSString stringWithFormat:@"Players: %@ (Verified: %@, CardBadges: %lu, Unknown: %@)",
                                  vm.playerCountText, vm.verifiedCountText, (unsigned long)cardCount, vm.unknownCountText];
        self.visibleRecords = [self.manager visibleRecords];
        self.emptyLabel.hidden = (self.visibleRecords.count > 0);
        self.emptyLabel.text = @"No authorized role data available.\nRoles remain Unknown.";
        HiddenRolePlayerRecord *selected = [self.manager selectedRecord];
        self.detailTextView.text = [self.manager.presenter formatDetailTextForRecord:selected];
    }
    [self.playerTable reloadData];
}

- (BOOL)containsTableView:(UIView *)view {
    return [view isDescendantOfView:self.playerTable];
}

- (void)willMoveToWindow:(nullable UIWindow *)newWindow {
    [super willMoveToWindow:newWindow];
    if (!newWindow) {
        [self stopLiveTimer];
    }
}

- (void)dealloc {
    [self stopLiveTimer];
}

- (void)startLiveTimerIfNeeded {
    if (self.liveRefreshTimer || !self.manager.showAllPlayerRoles) return;
    __weak typeof(self) weakSelf = self;
    self.liveRefreshTimer = [NSTimer scheduledTimerWithTimeInterval:2.5 repeats:YES block:^(NSTimer * _Nonnull timer) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.window || !strongSelf.manager.showAllPlayerRoles) {
            [timer invalidate];
            return;
        }
        [strongSelf handleRefresh];
    }];
}

- (void)stopLiveTimer {
    [self.liveRefreshTimer invalidate];
    self.liveRefreshTimer = nil;
}

- (void)refreshIfEnabled {
    if (self.manager.showAllPlayerRoles) {
        [self startLiveTimerIfNeeded];
        [self handleRefresh];
    } else {
        [self stopLiveTimer];
    }
}

- (void)handleShowRolesChanged:(UISwitch *)sender {
    self.manager.showAllPlayerRoles = sender.isOn;
    if (self.onShowAllToggled) self.onShowAllToggled(sender.isOn);
    if (sender.isOn) {
        [self startLiveTimerIfNeeded];
        [self handleRefresh];
    } else {
        [self stopLiveTimer];
        [self render];
    }
}

- (void)handleRefresh {
    __weak typeof(self) weakSelf = self;
    [self.manager refreshTestDataWithCompletion:^{
        [weakSelf render];
    }];
    [self render];
}

- (void)handleClear {
    self.searchField.text = @"";
    self.exportFeedbackLabel.text = @"Test session cleared";
    [self.manager clearTestSession];
    if (self.onSessionCleared) self.onSessionCleared();
    [self render];
}

- (void)handleExport {
    NSString *report = [self.manager exportReport];
    [UIPasteboard generalPasteboard].string = report ?: @"";
    self.exportFeedbackLabel.text = @"Exported report to clipboard";
    [self render];
}

- (void)handleSearchEdited:(UITextField *)sender {
    self.manager.searchQuery = sender.text ?: @"";
    [self render];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

#pragma mark - UITableViewDataSource & UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.visibleRecords.count;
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

    HiddenRolePlayerRecord *record = self.visibleRecords[(NSUInteger)indexPath.row];
    cell.textLabel.text = [self.manager.presenter formatRowTitleForRecord:record];
    cell.detailTextLabel.text = [self.manager.presenter formatRowSubtitleForRecord:record];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    HiddenRolePlayerRecord *record = self.visibleRecords[(NSUInteger)indexPath.row];
    if (record.playerId.length > 0) {
        self.manager.selectedPlayerId = record.playerId;
        [self render];
    }
}

@end
