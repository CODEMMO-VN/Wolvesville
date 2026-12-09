#import "HiddenRolesSectionView.h"
#import "HiddenRolesManager.h"
#import "ShowAllPlayerRolesController.h"
#import "AdsOverlayTheme.h"

@interface HiddenRolesSectionView ()
@property (nonatomic, strong) HiddenRolesManager *manager;
@property (nonatomic, strong) UIView *toggleCard;
@property (nonatomic, strong) UILabel *toggleLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UISwitch *showRolesSwitch;
@end

@implementation HiddenRolesSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(HiddenRolesManager *)manager {
    self = [super initWithFrame:frame];
    if (self) {
        _manager = manager;
        [self buildUIWithCardWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];
    }
    return self;
}

- (void)buildUIWithCardWidth:(CGFloat)cardW {
    self.toggleCard = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cardW, 74.0)];
    self.toggleCard.layer.cornerRadius = 10.0;
    self.toggleCard.layer.borderWidth = 1.0;
    [self addSubview:self.toggleCard];

    self.toggleLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 12.0, cardW - 80.0, 22.0)];
    self.toggleLabel.text = @"SHOW ALL PLAYER ROLES";
    self.toggleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    [self.toggleCard addSubview:self.toggleLabel];

    self.showRolesSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.showRolesSwitch.transform = CGAffineTransformMakeScale(0.78, 0.78);
    self.showRolesSwitch.center = CGPointMake(cardW - 34.0, 23.0);
    [self.showRolesSwitch addTarget:self action:@selector(handleShowRolesChanged:) forControlEvents:UIControlEventValueChanged];
    [self.toggleCard addSubview:self.showRolesSwitch];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 40.0, cardW - 24.0, 22.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightRegular];
    [self.toggleCard addSubview:self.statusLabel];
}

- (void)applyTheme {
    self.toggleCard.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.toggleCard.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.toggleLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.statusLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.showRolesSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.showRolesSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];
}

- (void)render {
    self.showRolesSwitch.on = self.manager.showAllPlayerRoles;
    if (!self.manager.showAllPlayerRoles) {
        self.statusLabel.text = @"In-Game Player Cards: OFF (Original UI)";
    } else {
        NSUInteger cardCount = [ShowAllPlayerRolesController sharedController].activeCardIndicatorCount;
        HiddenRolesDashboardViewModel *vm = [self.manager currentDashboard];
        self.statusLabel.text = [NSString stringWithFormat:@"In-Game Player Cards: ON (%lu active | %@)",
                                 (unsigned long)cardCount, vm.matchStateText ?: @"Lobby"];
    }
}

- (BOOL)containsTableView:(UIView *)view {
    return NO;
}

- (void)refreshIfEnabled {
    if (self.manager.showAllPlayerRoles) {
        __weak typeof(self) weakSelf = self;
        [self.manager refreshTestDataWithCompletion:^{
            [weakSelf render];
        }];
    }
    [self render];
}

- (void)handleShowRolesChanged:(UISwitch *)sender {
    self.manager.showAllPlayerRoles = sender.isOn;
    if (self.onShowAllToggled) {
        self.onShowAllToggled(sender.isOn);
    }
    if (sender.isOn) {
        __weak typeof(self) weakSelf = self;
        [self.manager refreshTestDataWithCompletion:^{
            [weakSelf render];
        }];
    }
    [self render];
}

@end
