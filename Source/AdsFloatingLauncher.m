#import "AdsFloatingLauncher.h"
#import "AdsOverlayTheme.h"
#import <QuartzCore/QuartzCore.h>

@interface AdsFloatingLauncher ()
@property (nonatomic, strong) CAShapeLayer *borderLayer;
@property (nonatomic, strong) CAShapeLayer *iconLayer;
@end

@implementation AdsFloatingLauncher

- (instancetype)initWithFrame:(CGRect)frame {
    CGRect fixed = CGRectMake(frame.origin.x, frame.origin.y, 48.0, 48.0);
    self = [super initWithFrame:fixed];
    if (self) {
        self.backgroundColor = [AdsOverlayTheme launcherBackgroundColor];
        self.layer.cornerRadius = 24.0;
        self.layer.masksToBounds = NO;
        self.layer.shadowColor = [AdsOverlayTheme accentCyanColor].CGColor;
        self.layer.shadowOpacity = 0.35f;
        self.layer.shadowRadius = 6.0;
        self.layer.shadowOffset = CGSizeZero;

        _borderLayer = [CAShapeLayer layer];
        _borderLayer.fillColor = [UIColor clearColor].CGColor;
        _borderLayer.strokeColor = [AdsOverlayTheme accentCyanColor].CGColor;
        _borderLayer.lineWidth = 1.5;
        _borderLayer.path = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:24.0].CGPath;
        [self.layer addSublayer:_borderLayer];

        // Vector shield + slider glyph (no emoji)
        UIBezierPath *glyph = [UIBezierPath bezierPath];
        [glyph moveToPoint:CGPointMake(24.0, 12.0)];
        [glyph addLineToPoint:CGPointMake(34.0, 16.0)];
        [glyph addLineToPoint:CGPointMake(34.0, 24.0)];
        [glyph addCurveToPoint:CGPointMake(24.0, 36.0) controlPoint1:CGPointMake(34.0, 30.0) controlPoint2:CGPointMake(29.5, 34.0)];
        [glyph addCurveToPoint:CGPointMake(14.0, 24.0) controlPoint1:CGPointMake(18.5, 34.0) controlPoint2:CGPointMake(14.0, 30.0)];
        [glyph addLineToPoint:CGPointMake(14.0, 16.0)];
        [glyph closePath];

        [glyph moveToPoint:CGPointMake(19.0, 22.0)];
        [glyph addLineToPoint:CGPointMake(29.0, 22.0)];
        [glyph moveToPoint:CGPointMake(19.0, 26.5)];
        [glyph addLineToPoint:CGPointMake(29.0, 26.5)];

        _iconLayer = [CAShapeLayer layer];
        _iconLayer.path = glyph.CGPath;
        _iconLayer.fillColor = [UIColor clearColor].CGColor;
        _iconLayer.strokeColor = [AdsOverlayTheme accentCyanColor].CGColor;
        _iconLayer.lineWidth = 1.7;
        _iconLayer.lineCap = kCALineCapRound;
        _iconLayer.lineJoin = kCALineJoinRound;
        [self.layer addSublayer:_iconLayer];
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
