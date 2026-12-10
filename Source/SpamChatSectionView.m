#import "SpamChatSectionView.h"
#import "SpamChatManager.h"
#import "AdsOverlayTheme.h"

@interface SpamChatSectionView () <UITextFieldDelegate>
@property (nonatomic, strong) SpamChatManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UISwitch *toggleSwitch;
@property (nonatomic, strong) UILabel *msgLabel;
@property (nonatomic, strong) UITextField *messageField;
@property (nonatomic, strong) UILabel *repeatLabel;
@property (nonatomic, strong) UIButton *repeatMinusBtn;
@property (nonatomic, strong) UIButton *repeatPlusBtn;
@property (nonatomic, strong) UILabel *intervalLabel;
@property (nonatomic, strong) UISlider *intervalSlider;
@property (nonatomic, strong) UILabel *progressLabel;
@property (nonatomic, strong) UILabel *statusDetailLabel;
@property (nonatomic, strong) UIButton *stopButton;
@end

@implementation SpamChatSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(SpamChatManager *)manager {
    self = [super initWithFrame:frame];
    if (self) {
        _manager = manager;
        [self buildUIWithWidth:CGRectGetWidth(frame)];
        [self applyTheme];
        [self render];
        __weak typeof(self) weakSelf = self;
        _manager.onStateUpdated = ^{
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakSelf render];
            });
        };
    }
    return self;
}

- (void)dealloc {
    self.manager.onStateUpdated = nil;
}

- (void)buildUIWithWidth:(CGFloat)cardW {
    self.cardView = [[UIView alloc] initWithFrame:self.bounds];
    self.cardView.layer.cornerRadius = 10.0;
    self.cardView.layer.borderWidth = 1.0;
    [self addSubview:self.cardView];

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 84.0, 20.0)];
    self.titleLabel.text = @"SPAM CHAT";
    self.titleLabel.font = [UIFont systemFontOfSize:12.0 weight:UIFontWeightBold];
    [self.cardView addSubview:self.titleLabel];

    self.toggleSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.toggleSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.toggleSwitch.center = CGPointMake(cardW - 34.0, 20.0);
    [self.toggleSwitch addTarget:self action:@selector(handleToggleChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.toggleSwitch];

    self.msgLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 34.0, cardW - 24.0, 14.0)];
    self.msgLabel.text = @"Message Content";
    self.msgLabel.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightMedium];
    [self.cardView addSubview:self.msgLabel];

    self.messageField = [[UITextField alloc] initWithFrame:CGRectMake(12.0, 50.0, cardW - 24.0, 28.0)];
    self.messageField.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightRegular];
    self.messageField.borderStyle = UITextBorderStyleNone;
    self.messageField.layer.cornerRadius = 6.0;
    self.messageField.layer.borderWidth = 0.8;
    self.messageField.returnKeyType = UIReturnKeyDone;
    self.messageField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.messageField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8.0, 28.0)];
    self.messageField.leftViewMode = UITextFieldViewModeAlways;
    self.messageField.placeholder = @"Enter chat message...";
    self.messageField.delegate = self;
    [self.messageField addTarget:self action:@selector(handleMessageChanged:) forControlEvents:UIControlEventEditingChanged];
    [self.cardView addSubview:self.messageField];

    self.repeatLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 86.0, cardW - 88.0, 22.0)];
    self.repeatLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.cardView addSubview:self.repeatLabel];

    self.repeatMinusBtn = [self makeStepButton:@"-" frame:CGRectMake(cardW - 72.0, 85.0, 28.0, 24.0)];
    [self.repeatMinusBtn addTarget:self action:@selector(handleRepeatMinus) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.repeatMinusBtn];

    self.repeatPlusBtn = [self makeStepButton:@"+" frame:CGRectMake(cardW - 40.0, 85.0, 28.0, 24.0)];
    [self.repeatPlusBtn addTarget:self action:@selector(handleRepeatPlus) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.repeatPlusBtn];

    self.intervalLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 114.0, cardW - 24.0, 16.0)];
    self.intervalLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightMedium];
    [self.cardView addSubview:self.intervalLabel];

    self.intervalSlider = [[UISlider alloc] initWithFrame:CGRectMake(12.0, 130.0, cardW - 24.0, 24.0)];
    self.intervalSlider.minimumValue = (float)kSpamChatMinIntervalSec;
    self.intervalSlider.maximumValue = (float)kSpamChatMaxIntervalSec;
    [self.intervalSlider addTarget:self action:@selector(handleIntervalChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.intervalSlider];

    self.progressLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 158.0, cardW - 24.0, 16.0)];
    self.progressLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold];
    [self.cardView addSubview:self.progressLabel];

    self.statusDetailLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 175.0, cardW - 24.0, 24.0)];
    self.statusDetailLabel.font = [UIFont systemFontOfSize:9.8 weight:UIFontWeightRegular];
    self.statusDetailLabel.numberOfLines = 2;
    [self.cardView addSubview:self.statusDetailLabel];

    self.stopButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.stopButton.frame = CGRectMake(12.0, 204.0, cardW - 24.0, 30.0);
    [self.stopButton setTitle:@"Stop" forState:UIControlStateNormal];
    self.stopButton.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    self.stopButton.layer.cornerRadius = 7.0;
    self.stopButton.layer.borderWidth = 1.0;
    [self.stopButton addTarget:self action:@selector(handleStopTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.stopButton];
}

- (UIButton *)makeStepButton:(NSString *)title frame:(CGRect)frame {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.frame = frame;
    [btn setTitle:title forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
    btn.layer.cornerRadius = 6.0;
    btn.layer.borderWidth = 0.8;
    return btn;
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.titleLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.msgLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.repeatLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.intervalLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.progressLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.statusDetailLabel.textColor = [AdsOverlayTheme textSecondaryColor];

    self.toggleSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.toggleSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];

    self.messageField.backgroundColor = [AdsOverlayTheme panelBackgroundColor];
    self.messageField.textColor = [AdsOverlayTheme textPrimaryColor];
    self.messageField.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;

    self.intervalSlider.minimumTrackTintColor = [AdsOverlayTheme accentColor];
    self.intervalSlider.maximumTrackTintColor = [AdsOverlayTheme borderColor];

    for (UIButton *btn in @[self.repeatMinusBtn, self.repeatPlusBtn, self.stopButton]) {
        btn.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
        btn.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
        [btn setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
    }
}

- (void)render {
    self.toggleSwitch.on = self.manager.enabled;
    if (!self.messageField.isFirstResponder && ![self.messageField.text isEqualToString:self.manager.messageContent]) {
        self.messageField.text = self.manager.messageContent;
    }
    self.repeatLabel.text = [NSString stringWithFormat:@"Repeat Count: %ld / %ld",
                             (long)self.manager.repeatCount, (long)kSpamChatMaxRepeatCount];
    self.intervalSlider.value = (float)self.manager.intervalSeconds;
    self.intervalLabel.text = [NSString stringWithFormat:@"Interval: %.1fs (1-30s)", self.manager.intervalSeconds];

    NSString *statusStr = SpamChatStatusLabel(self.manager.status);
    self.progressLabel.text = [NSString stringWithFormat:@"Progress: %ld / %ld | Status: %@",
                               (long)self.manager.confirmedCount,
                               (long)self.manager.repeatCount,
                               statusStr];
    self.statusDetailLabel.text = self.manager.statusReason ?: @"Ready";

    BOOL canStop = (self.manager.status == SpamChatStatusRunning || self.manager.enabled);
    self.stopButton.enabled = canStop;
    self.stopButton.alpha = canStop ? 1.0 : 0.5;
}

- (void)handleToggleChanged:(UISwitch *)sender {
    [self.messageField resignFirstResponder];
    [self.manager setMessageContent:self.messageField.text ?: @""];
    [self.manager setSpamChatEnabled:sender.isOn];
    [self render];
}

- (void)handleMessageChanged:(UITextField *)sender {
    [self.manager setMessageContent:sender.text ?: @""];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self.manager setMessageContent:textField.text ?: @""];
    return YES;
}

- (void)handleRepeatMinus {
    [self.manager setRepeatCount:self.manager.repeatCount - 1];
}

- (void)handleRepeatPlus {
    [self.manager setRepeatCount:self.manager.repeatCount + 1];
}

- (void)handleIntervalChanged:(UISlider *)sender {
    double snapped = round(sender.value * 2.0) / 2.0;
    [self.manager setIntervalSeconds:snapped];
}

- (void)handleStopTapped {
    [self.manager stopWithReason:@"Stopped by user"];
}

@end
