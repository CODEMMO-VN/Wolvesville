#import "MiscSectionView.h"
#import "MiscManager.h"
#import "AdsOverlayTheme.h"

@interface MiscSectionView ()
@property (nonatomic, strong) MiscManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) UILabel *targetSeatLabel;
@property (nonatomic, strong) UISlider *targetSeatSlider;
@property (nonatomic, strong) UILabel *selectedItemLabel;
@property (nonatomic, strong) UIButton *selectItemButton;
@property (nonatomic, strong) UILabel *intervalLabel;
@property (nonatomic, strong) UIButton *resetIntervalButton;
@property (nonatomic, strong) UISlider *intervalSlider;
@property (nonatomic, strong) UISwitch *spamThrowSwitch;
@property (nonatomic, strong) UIButton *triggerButton;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UISwitch *curtainSwitch;
@end

@implementation MiscSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(MiscManager *)manager {
    self = [super initWithFrame:frame];
    if (self) {
        _manager = manager;
        _primaryLabels = [NSMutableArray array];
        [self buildUIWithCardWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];
        __weak typeof(self) weakSelf = self;
        _manager.throwItemController.onStateUpdated = ^{
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf render];
            });
        };
    }
    return self;
}

- (void)dealloc {
    self.manager.throwItemController.onStateUpdated = nil;
}

- (UILabel *)addLabel:(NSString *)text frame:(CGRect)frame font:(UIFont *)font {
    UILabel *lbl = [[UILabel alloc] initWithFrame:frame];
    lbl.text = text;
    lbl.font = font;
    [self.primaryLabels addObject:lbl];
    [self.cardView addSubview:lbl];
    return lbl;
}

- (void)buildUIWithCardWidth:(CGFloat)cardW {
    self.cardView = [[UIView alloc] initWithFrame:self.bounds];
    self.cardView.layer.cornerRadius = 10.0;
    self.cardView.layer.borderWidth = 1.0;
    [self addSubview:self.cardView];

    [self addLabel:@"SPAM THROW ITEM"
             frame:CGRectMake(12.0, 10.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.5 weight:UIFontWeightBold]];

    self.spamThrowSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.spamThrowSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.spamThrowSwitch.center = CGPointMake(cardW - 34.0, 21.0);
    [self.spamThrowSwitch addTarget:self action:@selector(handleSpamThrowChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.spamThrowSwitch];

    self.targetSeatLabel = [self addLabel:@"Target Seat: 1"
                                    frame:CGRectMake(12.0, 40.0, cardW - 24.0, 18.0)
                                     font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]];

    self.targetSeatSlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 60.0, cardW - 24.0, 24.0)];
    self.targetSeatSlider.minimumValue = 1.0f;
    self.targetSeatSlider.maximumValue = 16.0f;
    [self.targetSeatSlider addTarget:self action:@selector(handleTargetSeatChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.targetSeatSlider];

    self.selectedItemLabel = [self addLabel:@"Item: Auto"
                                      frame:CGRectMake(12.0, 92.0, cardW - 96.0, 22.0)
                                       font:[UIFont systemFontOfSize:10.5 weight:UIFontWeightMedium]];
    self.selectedItemLabel.lineBreakMode = NSLineBreakByTruncatingTail;

    self.selectItemButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.selectItemButton.frame = CGRectMake(cardW - 78.0, 90.0, 66.0, 26.0);
    [self.selectItemButton setTitle:@"Select" forState:UIControlStateNormal];
    self.selectItemButton.titleLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
    self.selectItemButton.layer.cornerRadius = 6.0;
    self.selectItemButton.layer.borderWidth = 1.0;
    [self.selectItemButton addTarget:self action:@selector(handleSelectItemPressed) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.selectItemButton];

    self.intervalLabel = [self addLabel:@"Spam Interval: 1.5s"
                                  frame:CGRectMake(12.0, 124.0, cardW - 96.0, 20.0)
                                   font:[UIFont systemFontOfSize:10.5 weight:UIFontWeightMedium]];

    self.resetIntervalButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.resetIntervalButton.frame = CGRectMake(cardW - 78.0, 121.0, 66.0, 24.0);
    [self.resetIntervalButton setTitle:@"Reset" forState:UIControlStateNormal];
    self.resetIntervalButton.titleLabel.font = [UIFont systemFontOfSize:10.0 weight:UIFontWeightSemibold];
    self.resetIntervalButton.layer.cornerRadius = 6.0;
    self.resetIntervalButton.layer.borderWidth = 1.0;
    [self.resetIntervalButton addTarget:self action:@selector(handleResetIntervalPressed) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.resetIntervalButton];

    self.intervalSlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 146.0, cardW - 24.0, 24.0)];
    self.intervalSlider.minimumValue = 0.5f;
    self.intervalSlider.maximumValue = 5.0f;
    [self.intervalSlider addTarget:self action:@selector(handleIntervalChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.intervalSlider];

    self.triggerButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.triggerButton.frame = CGRectMake(12.0, 176.0, cardW - 24.0, 30.0);
    [self.triggerButton setTitle:@"Validate & Throw (1x)" forState:UIControlStateNormal];
    self.triggerButton.titleLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold];
    self.triggerButton.layer.cornerRadius = 8.0;
    self.triggerButton.layer.borderWidth = 1.0;
    [self.triggerButton addTarget:self action:@selector(handleTriggerPressed) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.triggerButton];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 212.0, cardW - 24.0, 46.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.statusLabel.numberOfLines = 3;
    [self.cardView addSubview:self.statusLabel];

    [self addLabel:@"REMOVE 1ST-NIGHT CURTAIN"
             frame:CGRectMake(12.0, 266.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold]];

    self.curtainSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.curtainSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.curtainSwitch.center = CGPointMake(cardW - 34.0, 277.0);
    [self.curtainSwitch addTarget:self action:@selector(handleCurtainChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.curtainSwitch];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    for (UILabel *lbl in self.primaryLabels) {
        lbl.textColor = [AdsOverlayTheme textPrimaryColor];
    }
    self.statusLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.spamThrowSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.spamThrowSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];
    self.curtainSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.curtainSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];
    self.targetSeatSlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.targetSeatSlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];
    self.intervalSlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.intervalSlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];
    for (UIButton *btn in @[self.triggerButton, self.selectItemButton, self.resetIntervalButton]) {
        btn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        btn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }
}

- (void)render {
    self.targetSeatSlider.value = (float)self.manager.settings.throwTargetSeatIndex;
    self.targetSeatLabel.text = [NSString stringWithFormat:@"Target Seat: %ld", (long)self.manager.settings.throwTargetSeatIndex];
    self.selectedItemLabel.text = [NSString stringWithFormat:@"Item: %@", [self.manager selectedItemSummaryText]];
    NSTimeInterval iv = self.manager.settings.spamIntervalSeconds;
    self.intervalSlider.value = (float)iv;
    self.intervalLabel.text = [NSString stringWithFormat:@"Spam Interval: %.1fs", iv];
    self.spamThrowSwitch.on = self.manager.throwItemController.enabled;
    self.curtainSwitch.on = self.manager.settings.removeFirstNightCurtainEnabled;
    self.triggerButton.enabled = self.manager.throwItemController.enabled;
    self.triggerButton.alpha = self.manager.throwItemController.enabled ? 1.0 : 0.55;
    self.statusLabel.text = [self.manager summaryStatusText];
}

- (void)handleTargetSeatChanged:(UISlider *)sender {
    NSInteger rounded = (NSInteger)(sender.value + 0.5f);
    sender.value = (float)rounded;
    [self.manager setThrowTargetSeatIndex:rounded];
    [self render];
}

- (void)handleIntervalChanged:(UISlider *)sender {
    float stepped = roundf(sender.value * 10.0f) / 10.0f;
    if (stepped < 0.5f) stepped = 0.5f;
    if (stepped > 5.0f) stepped = 5.0f;
    sender.value = stepped;
    [self.manager setSpamIntervalSeconds:(NSTimeInterval)stepped];
    [self render];
}

- (void)handleResetIntervalPressed {
    [self.manager resetSpamIntervalDefault];
    [self render];
}

- (void)handleSelectItemPressed {
    NSArray<ThrowItemCatalogEntry *> *items = [self.manager refreshAvailableThrowItems];
    UIViewController *presenter = self.window.rootViewController;
    while (presenter.presentedViewController) {
        presenter = presenter.presentedViewController;
    }
    if (!presenter) {
        if (items.count > 0) {
            [self.manager setSelectedThrowItemId:items.firstObject.itemId];
        }
        [self render];
        return;
    }

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Select Throw Item"
                                                                   message:items.count > 0 ? @"Choose an owned item from inventory" : @"No owned non-gift throw items found in current runtime"
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) weakSelf = self;
    [sheet addAction:[UIAlertAction actionWithTitle:@"Auto (Game Default / First Owned)"
                                              style:UIAlertActionStyleDefault
                                            handler:^(__unused UIAlertAction *action) {
        [weakSelf.manager setSelectedThrowItemId:@""];
        [weakSelf render];
    }]];
    for (ThrowItemCatalogEntry *entry in items) {
        [sheet addAction:[UIAlertAction actionWithTitle:[entry displayLabel]
                                                  style:UIAlertActionStyleDefault
                                                handler:^(__unused UIAlertAction *action) {
            [weakSelf.manager setSelectedThrowItemId:entry.itemId];
            [weakSelf render];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    if (sheet.popoverPresentationController) {
        sheet.popoverPresentationController.sourceView = self.selectItemButton;
        sheet.popoverPresentationController.sourceRect = self.selectItemButton.bounds;
    }
    [presenter presentViewController:sheet animated:YES completion:nil];
}

- (void)handleSpamThrowChanged:(UISwitch *)sender {
    [self.manager setSpamThrowEnabled:sender.isOn];
    [self render];
}

- (void)handleTriggerPressed {
    [self.manager runThrowDiagnosticAndExecute:YES];
    [self render];
}

- (void)handleCurtainChanged:(UISwitch *)sender {
    [self.manager setRemoveFirstNightCurtainEnabled:sender.isOn];
    [self render];
}

@end
