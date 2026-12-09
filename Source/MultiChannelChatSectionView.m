#import "MultiChannelChatSectionView.h"
#import "MultiChannelChatManager.h"
#import "AdsOverlayTheme.h"

@interface MultiChannelChatSectionView ()
@property (nonatomic, strong) MultiChannelChatManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) NSMutableArray<UILabel *> *secondaryLabels;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, UISwitch *> *channelSwitches;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, UILabel *> *channelCountLabels;
@property (nonatomic, strong) UIButton *allOnButton;
@property (nonatomic, strong) UIButton *resetButton;
@property (nonatomic, strong) UILabel *summaryLabel;
@end

@implementation MultiChannelChatSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(MultiChannelChatManager *)manager {
    self = [super initWithFrame:frame];
    if (self) {
        _manager = manager;
        _primaryLabels = [NSMutableArray array];
        _secondaryLabels = [NSMutableArray array];
        _channelSwitches = [NSMutableDictionary dictionary];
        _channelCountLabels = [NSMutableDictionary dictionary];
        [self buildUIWithCardWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];

        __weak typeof(self) weakSelf = self;
        _manager.onStateUpdated = ^{
            [weakSelf render];
        };
    }
    return self;
}

- (void)dealloc {
    self.manager.onStateUpdated = nil;
}

- (void)buildUIWithCardWidth:(CGFloat)cardW {
    self.cardView = [[UIView alloc] initWithFrame:self.bounds];
    self.cardView.layer.cornerRadius = 10.0;
    self.cardView.layer.borderWidth = 1.0;
    [self addSubview:self.cardView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 140.0, 20.0)];
    title.text = @"Channel Type:";
    title.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    [self.primaryLabels addObject:title];
    [self.cardView addSubview:title];

    self.allOnButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.allOnButton.frame = CGRectMake(cardW - 122.0, 8.0, 52.0, 22.0);
    [self.allOnButton setTitle:@"All ON" forState:UIControlStateNormal];
    self.allOnButton.titleLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightSemibold];
    self.allOnButton.layer.cornerRadius = 6.0;
    self.allOnButton.layer.borderWidth = 0.8;
    [self.allOnButton addTarget:self action:@selector(handleAllOnTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.allOnButton];

    self.resetButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.resetButton.frame = CGRectMake(cardW - 64.0, 8.0, 52.0, 22.0);
    [self.resetButton setTitle:@"Reset" forState:UIControlStateNormal];
    self.resetButton.titleLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightSemibold];
    self.resetButton.layer.cornerRadius = 6.0;
    self.resetButton.layer.borderWidth = 0.8;
    [self.resetButton addTarget:self action:@selector(handleResetTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.resetButton];

    CGFloat y = 36.0;
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];

        UILabel *nameLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, y, 108.0, 22.0)];
        nameLabel.text = [MultiChannelChatFilterPolicy displayNameForChannel:ch];
        nameLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
        [self.primaryLabels addObject:nameLabel];
        [self.cardView addSubview:nameLabel];

        UILabel *countLabel = [[UILabel alloc] initWithFrame:CGRectMake(120.0, y, cardW - 182.0, 22.0)];
        countLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
        countLabel.textAlignment = NSTextAlignmentRight;
        [self.secondaryLabels addObject:countLabel];
        [self.cardView addSubview:countLabel];
        self.channelCountLabels[chNum] = countLabel;

        UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
        sw.tag = (NSInteger)ch;
        sw.transform = CGAffineTransformMakeScale(0.72, 0.72);
        sw.center = CGPointMake(cardW - 32.0, y + 11.0);
        [sw addTarget:self action:@selector(handleChannelSwitchChanged:) forControlEvents:UIControlEventValueChanged];
        [self.cardView addSubview:sw];
        self.channelSwitches[chNum] = sw;

        y += 28.0;
    }

    self.summaryLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, y + 4.0, cardW - 24.0, 32.0)];
    self.summaryLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.summaryLabel.numberOfLines = 2;
    [self.secondaryLabels addObject:self.summaryLabel];
    [self.cardView addSubview:self.summaryLabel];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;

    for (UILabel *lbl in self.primaryLabels) {
        lbl.textColor = [AdsOverlayTheme textPrimaryColor];
    }
    for (UILabel *lbl in self.secondaryLabels) {
        lbl.textColor = [AdsOverlayTheme textSecondaryColor];
    }
    for (UISwitch *sw in self.channelSwitches.allValues) {
        sw.onTintColor = [AdsOverlayTheme switchOnTintColor];
        sw.thumbTintColor = [AdsOverlayTheme switchThumbColor];
    }
    for (UIButton *btn in @[self.allOnButton, self.resetButton]) {
        btn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        btn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }
}

- (void)render {
    for (NSNumber *chNum in [MultiChannelChatFilterPolicy supportedChannels]) {
        MultiChannelChatChannel ch = (MultiChannelChatChannel)[chNum integerValue];
        BOOL locked = [self.manager.policy isChannelLocked:ch];
        UISwitch *sw = self.channelSwitches[chNum];
        sw.on = [self.manager.policy isChannelEnabled:ch];
        sw.enabled = !locked;
        sw.alpha = locked ? 0.85 : 1.0;
        UILabel *countLbl = self.channelCountLabels[chNum];
        countLbl.text = [self.manager channelStatusSummaryForChannel:ch];
    }
    self.summaryLabel.text = [self.manager overallStatusSummary];
}

- (void)handleChannelSwitchChanged:(UISwitch *)sender {
    MultiChannelChatChannel ch = (MultiChannelChatChannel)sender.tag;
    if ([self.manager.policy isChannelLocked:ch] && !sender.isOn) {
        [sender setOn:YES animated:YES];
    }
    [self.manager setChannel:ch enabled:sender.isOn];
    [self render];
}

- (void)handleAllOnTapped {
    [self.manager setAllChannelsEnabled:YES];
    [self render];
}

- (void)handleResetTapped {
    [self.manager resetToDefaults];
    [self render];
}

@end
