#import "AnonymousIdentitySectionView.h"
#import "AnonymousIdentityManager.h"
#import "AdsOverlayTheme.h"

@interface AnonymousIdentitySectionView ()
@property (nonatomic, strong) AnonymousIdentityManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UISwitch *toggleSwitch;
@property (nonatomic, strong) UILabel *statusLabel;
@end

@implementation AnonymousIdentitySectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(AnonymousIdentityManager *)manager {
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

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 84.0, 22.0)];
    self.titleLabel.text = @"ANONYMOUS IDENTITY";
    self.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    [self.cardView addSubview:self.titleLabel];

    self.toggleSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.toggleSwitch.transform = CGAffineTransformMakeScale(0.76, 0.76);
    self.toggleSwitch.center = CGPointMake(cardW - 34.0, 21.0);
    [self.toggleSwitch addTarget:self action:@selector(handleToggleChanged:) forControlEvents:UIControlEventValueChanged];
    [self.cardView addSubview:self.toggleSwitch];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 38.0, cardW - 24.0, 34.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.statusLabel.numberOfLines = 2;
    [self.cardView addSubview:self.statusLabel];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.titleLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.statusLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.toggleSwitch.onTintColor = [AdsOverlayTheme switchOnTintColor];
    self.toggleSwitch.thumbTintColor = [AdsOverlayTheme switchThumbColor];
}

- (void)render {
    self.toggleSwitch.on = self.manager.enabled;
    self.statusLabel.text = [self.manager summaryStatusText];
}

- (void)handleToggleChanged:(UISwitch *)sender {
    [self.manager setAnonymousIdentityEnabled:sender.isOn];
    [self render];
}

@end
