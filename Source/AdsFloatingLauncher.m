#import "AdsFloatingLauncher.h"
#import "AdsOverlayTheme.h"
#import "AdsLogoData.h"
#import <QuartzCore/QuartzCore.h>

@interface AdsFloatingLauncher ()
@property (nonatomic, strong) UIImageView *logoImageView;
@end

@implementation AdsFloatingLauncher

- (instancetype)initWithFrame:(CGRect)frame {
    CGFloat sizePt = MIN(MAX(CGRectGetWidth(frame) > 0 ? CGRectGetWidth(frame) : 48.0, 44.0), 56.0);
    CGRect fixed = CGRectMake(frame.origin.x, frame.origin.y, sizePt, sizePt);
    self = [super initWithFrame:fixed];
    if (self) {
        [self applyTheme];

        NSData *pngData = [NSData dataWithBytesNoCopy:(void *)kAdsNinjaLogoPng
                                               length:kAdsNinjaLogoPngLen
                                         freeWhenDone:NO];
        UIImage *logo = [UIImage imageWithData:pngData];
        _logoImageView = [[UIImageView alloc] initWithFrame:CGRectInset(self.bounds, 4.0, 4.0)];
        _logoImageView.image = logo;
        _logoImageView.contentMode = UIViewContentModeScaleAspectFill;
        _logoImageView.clipsToBounds = YES;
        _logoImageView.userInteractionEnabled = NO;
        [self addSubview:_logoImageView];

        [self applyLauncherSize:sizePt];
    }
    return self;
}

- (void)applyLauncherSize:(CGFloat)sizePt {
    CGFloat clamped = MIN(MAX(sizePt, 44.0), 56.0);
    CGPoint prevCenter = self.center;
    self.bounds = CGRectMake(0, 0, clamped, clamped);
    if (!CGPointEqualToPoint(prevCenter, CGPointZero)) {
        self.center = prevCenter;
    }
    self.layer.cornerRadius = clamped * 0.5;
    self.layer.shadowPath = [UIBezierPath bezierPathWithOvalInRect:self.bounds].CGPath;

    CGRect inset = CGRectInset(self.bounds, 4.0, 4.0);
    self.logoImageView.frame = inset;
    self.logoImageView.layer.cornerRadius = CGRectGetWidth(inset) * 0.5;
}

- (void)applyTheme {
    self.backgroundColor = [AdsOverlayTheme launcherBackgroundColor];
    self.layer.borderWidth = 1.5;
    self.layer.borderColor = [AdsOverlayTheme borderColor].CGColor;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.35f;
    self.layer.shadowRadius = 6.0;
    self.layer.shadowOffset = CGSizeZero;
}

- (void)setCompactDimmed:(BOOL)dimmed {
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.20 delay:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{
        weakSelf.alpha = dimmed ? 0.72 : 1.0;
    } completion:nil];
}

@end
