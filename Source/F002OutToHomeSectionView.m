#import "F002OutToHomeSectionView.h"
#import "F002OutToHomeManager.h"
#import "AdsOverlayTheme.h"

@interface F002OutToHomeSectionView ()
@property (nonatomic, strong) F002OutToHomeManager *manager;
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *outToHomeButton;
@end

@implementation F002OutToHomeSectionView

- (instancetype)initWithFrame:(CGRect)frame manager:(F002OutToHomeManager *)manager {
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

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 10.0, cardW - 24.0, 18.0)];
    self.titleLabel.text = @"F-002 OUT TO HOME";
    self.titleLabel.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightBold];
    [self.cardView addSubview:self.titleLabel];

    self.outToHomeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.outToHomeButton.frame = CGRectMake(12.0, 34.0, cardW - 24.0, 30.0);
    [self.outToHomeButton setTitle:@"OUT TO HOME" forState:UIControlStateNormal];
    self.outToHomeButton.titleLabel.font = [UIFont systemFontOfSize:11.0 weight:UIFontWeightSemibold];
    self.outToHomeButton.layer.cornerRadius = 8.0;
    self.outToHomeButton.layer.borderWidth = 1.0;
    [self.outToHomeButton addTarget:self action:@selector(handleOutToHomePressed) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.outToHomeButton];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12.0, 70.0, cardW - 24.0, 34.0)];
    self.statusLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightRegular];
    self.statusLabel.numberOfLines = 2;
    [self.cardView addSubview:self.statusLabel];
}

- (void)applyTheme {
    self.cardView.backgroundColor = [AdsOverlayTheme cardBackgroundColor];
    self.cardView.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.titleLabel.textColor = [AdsOverlayTheme textPrimaryColor];
    self.statusLabel.textColor = [AdsOverlayTheme textSecondaryColor];
    self.outToHomeButton.backgroundColor = [AdsOverlayTheme surfaceElevatedColor];
    self.outToHomeButton.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    [self.outToHomeButton setTitleColor:[AdsOverlayTheme textPrimaryColor] forState:UIControlStateNormal];
}

- (void)render {
    BOOL processing = (self.manager.status == F002OutToHomeStatusProcessing);
    self.outToHomeButton.enabled = !processing;
    self.outToHomeButton.alpha = processing ? 0.55 : 1.0;
    self.statusLabel.text = [self.manager summaryStatusText];
}

- (void)handleOutToHomePressed {
    self.outToHomeButton.enabled = NO;
    __weak typeof(self) weakSelf = self;
    [self.manager triggerOutToHomeWithCompletion:^(BOOL dispatched, NSString * _Nonnull detail) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf render];
        });
    }];
}

@end
