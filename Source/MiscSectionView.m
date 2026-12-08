#import "MiscSectionView.h"
#import "MiscManager.h"
#import "AdsOverlayTheme.h"

@interface MiscSectionView ()
@property (nonatomic, strong) MiscManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) NSMutableArray<UILabel *> *primaryLabels;
@property (nonatomic, strong) UISwitch *voiceDeadSwitch;
@property (nonatomic, strong) UISwitch *voiceMutedSwitch;
@property (nonatomic, strong) UILabel *idxToLabel;
@property (nonatomic, strong) UISlider *idxToSlider;
@property (nonatomic, strong) UISwitch *spamThrowSwitch;
@property (nonatomic, strong) UILabel *statusLabel;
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

    [self addLabel:@"MISC (STAGING TEST)"
             frame:CGRectMake(12.0, 8.0, cardW - 24.0, 20.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightBold]];

    [self addLabel:@"Voice Chat Khi Chet"
             frame:CGRectMake(12.0, 34.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]];
    self.voiceDeadSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.voiceDeadSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    self.voiceDeadSwitch.center = CGPointMake(cardW - 34.0, 45.0);
    [self.voiceDeadSwitch addTarget:self action:@selector(handleVoiceDeadChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.voiceDeadSwitch];

    [self addLabel:@"Voice Chat Khi Bi Cam"
             frame:CGRectMake(12.0, 62.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]];
    self.voiceMutedSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.voiceMutedSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    self.voiceMutedSwitch.center = CGPointMake(cardW - 34.0, 73.0);
    [self.voiceMutedSwitch addTarget:self action:@selector(handleVoiceMutedChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.voiceMutedSwitch];

    self.idxToLabel = [self addLabel:@"IdxTo (seatIdxTo): 1"
                               frame:CGRectMake(12.0, 90.0, cardW - 24.0, 20.0)
                                font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]];

    self.idxToSlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 110.0, cardW - 24.0, 22.0)];
    self.idxToSlider.minimumValue = 1.0f;
    self.idxToSlider.maximumValue = 16.0f;
    [self.idxToSlider addTarget:self action:@selector(handleIdxToChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.idxToSlider];

    [self addLabel:@"Spam Throw Item"
             frame:CGRectMake(12.0, 136.0, cardW - 84.0, 22.0)
              font:[UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium]];
    self.spamThrowSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.spamThrowSwitch.transform = CGAffineTransformMakeScale(0.74, 0.74);
    self.spamThrowSwitch.center = CGPointMake(cardW - 34.0, 147.0);
    [self.spamThrowSwitch addTarget:self action:@selector(handleSpamThrowChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.spamThrowSwitch];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 162.0, cardW - 24.0, 24.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.statusLabel.numberOfLines = 2;
    [self.cardView addSubview:self.statusLabel];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    for (UILabel *lbl in self.primaryLabels) {
        lbl.textColor = [AdsOverlayTheme textPrimaryColor];
    }
    self.statusLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    for (UISwitch *sw in @[self.voiceDeadSwitch, self.voiceMutedSwitch, self.spamThrowSwitch]) {
        sw.onTintColor = [AdsOverlayTheme switchOnTintColor];
        sw.thumbTintColor = [AdsOverlayTheme switchThumbColor];
    }
    self.idxToSlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.idxToSlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];
}

- (void)render {
    self.voiceDeadSwitch.on = self.manager.voiceDeadController.enabled;
    self.voiceMutedSwitch.on = self.manager.voiceMutedController.enabled;
    self.idxToSlider.value = (float)self.manager.idxToController.seatIdxTo;
    self.idxToLabel.text = [NSString stringWithFormat:@"IdxTo (seatIdxTo): %ld", (long)self.manager.idxToController.seatIdxTo];
    self.spamThrowSwitch.on = self.manager.throwItemController.enabled;
    self.statusLabel.text = [self.manager summaryStatusText];
}

- (void)handleVoiceDeadChanged:(UISwitch *)sender {
    [self.manager setVoiceWhenDeadEnabled:sender.isOn];
    [self render];
}

- (void)handleVoiceMutedChanged:(UISwitch *)sender {
    [self.manager setVoiceWhenMutedEnabled:sender.isOn];
    [self render];
}

- (void)handleIdxToChanged:(UISlider *)sender {
    NSInteger rounded = (NSInteger)(sender.value + 0.5f);
    sender.value = (float)rounded;
    [self.manager setIdxToSeatIndex:rounded];
    self.idxToLabel.text = [NSString stringWithFormat:@"IdxTo (seatIdxTo): %ld", (long)self.manager.idxToController.seatIdxTo];
}

- (void)handleSpamThrowChanged:(UISwitch *)sender {
    [self.manager setSpamThrowEnabled:sender.isOn];
    [self render];
}

@end
