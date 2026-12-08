#import "AdsFloatingLauncher.h"
#import "AdsOverlayTheme.h"
#import "AdsLogoData.h"
#import <QuartzCore/QuartzCore.h>

@interface AdsFloatingLauncher ()
@property (nonatomic, strong) UIImageView *logoImageView;
@end

@implementation AdsFloatingLauncher

- (instancetype)initWithFrame:(CGRect)frame {
    CGRect fixed = CGRectMake(frame.origin.x, frame.origin.y, 48.0, 48.0);
    self = [super initWithFrame:fixed];
    if (self) {
        self.backgroundColor = [AdsOverlayTheme launcherBackgroundColor];
        self.layer.cornerRadius = 24.0;
        self.layer.borderWidth = 1.5;
        self.layer.borderColor = [UIColor colorWithWhite:0.90 alpha:0.85].CGColor;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.55f;
        self.layer.shadowRadius = 8.0;
        self.layer.shadowOffset = CGSizeMake(0, 3);

        NSData *pngData = [NSData dataWithBytesNoCopy:(void *)kAdsNinjaLogoPng
                                               length:kAdsNinjaLogoPngLen
                                         freeWhenDone:NO];
        UIImage *logo = [UIImage imageWithData:pngData];
        _logoImageView = [[UIImageView alloc] initWithFrame:CGRectInset(self.bounds, 4.0, 4.0)];
        _logoImageView.image = logo;
        _logoImageView.contentMode = UIViewContentModeScaleAspectFill;
        _logoImageView.layer.cornerRadius = 20.0;
        _logoImageView.clipsToBounds = YES;
        _logoImageView.userInteractionEnabled = NO;
        [self addSubview:_logoImageView];
    }
    return self;
}

- (void)setCompactDimmed:(BOOL)dimmed {
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.20 animations:^{
        weakSelf.alpha = dimmed ? 0.72 : 1.0;
    }];
}

@end
