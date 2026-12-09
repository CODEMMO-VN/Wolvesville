#import "MiscSectionView.h"
#import "MiscManager.h"
#import "AdsOverlayTheme.h"

@interface MiscSectionView ()
@property (nonatomic, strong) MiscManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) UILabel *targetSeatLabel;
@property (nonatomic, strong) UISlider *targetSeatSlider;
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
    }
    return self;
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

    self.triggerButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.triggerButton.frame = CGRectMake(12.0, 90.0, cardW - 24.0, 30.0);
    [self.triggerButton setTitle:@"Validate & Throw (1x)" forState:UIControlStateNormal];
    self.triggerButton.titleLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold];
    self.triggerButton.layer.cornerRadius = 8.0;
    self.triggerButton.layer.borderWidth = 1.0;
    [self.triggerButton addTarget:self action:@selector(handleTriggerPressed) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.triggerButton];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 126.0, cardW - 24.0, 34.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.statusLabel.numberOfLines = 2;
    [self.cardView addSubview:self.statusLabel];

    [self addLabel:@"REMOVE 1ST-NIGHT CURTAIN"
             frame:CGRectMake(12.0, 168.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold]];

    self.curtainSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.curtainSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.curtainSwitch.center = CGPointMake(cardW - 34.0, 179.0);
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
    self.triggerButton.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
    self.triggerButton.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    [self.triggerButton setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
}

- (void)render {
    self.targetSeatSlider.value = (float)self.manager.settings.throwTargetSeatIndex;
    self.targetSeatLabel.text = [NSString stringWithFormat:@"Target Seat: %ld", (long)self.manager.settings.throwTargetSeatIndex];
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
