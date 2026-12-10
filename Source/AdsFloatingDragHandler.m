#import "AdsFloatingDragHandler.h"
#import "AdsFloatingPositionStore.h"
#import "AdsDiagnosticLogger.h"

@interface AdsFloatingDragHandler ()
@property (nonatomic, weak) UIView *targetView;
@property (nonatomic, weak) UIView *containerView;
@property (nonatomic, strong) AdsFloatingPositionStore *store;
@property (nonatomic, assign) CGPoint dragStartCenter;
@property (nonatomic, assign) BOOL isDragging;
@end

@implementation AdsFloatingDragHandler

- (instancetype)initWithTargetView:(UIView *)targetView
                     containerView:(UIView *)containerView
                             store:(AdsFloatingPositionStore *)store {
    self = [super init];
    if (self) {
        _targetView = targetView;
        _containerView = containerView;
        _store = store;

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        pan.minimumNumberOfTouches = 1;
        pan.maximumNumberOfTouches = 1;

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
        [tap requireGestureRecognizerToFail:pan];

        [targetView addGestureRecognizer:pan];
        [targetView addGestureRecognizer:tap];
    }
    return self;
}

- (CGRect)safeBoundsForTarget {
    if (!self.containerView || !self.targetView) return CGRectZero;
    UIEdgeInsets insets = self.containerView.safeAreaInsets;
    CGRect bounds = self.containerView.bounds;
    CGFloat halfW = CGRectGetWidth(self.targetView.bounds) * 0.5;
    CGFloat halfH = CGRectGetHeight(self.targetView.bounds) * 0.5;
    CGFloat minX = insets.left + halfW + 8.0;
    CGFloat maxX = CGRectGetWidth(bounds) - insets.right - halfW - 8.0;
    CGFloat minY = insets.top + halfH + 8.0;
    CGFloat maxY = CGRectGetHeight(bounds) - insets.bottom - halfH - 8.0;
    if (maxX < minX) maxX = minX;
    if (maxY < minY) maxY = minY;
    return CGRectMake(minX, minY, maxX - minX, maxY - minY);
}

- (CGPoint)clampCenter:(CGPoint)center {
    CGRect safe = [self safeBoundsForTarget];
    CGFloat x = MIN(MAX(center.x, CGRectGetMinX(safe)), CGRectGetMaxX(safe));
    CGFloat y = MIN(MAX(center.y, CGRectGetMinY(safe)), CGRectGetMaxY(safe));
    return CGPointMake(x, y);
}

- (void)applyStoredPosition {
    if (!self.targetView) return;
    CGPoint norm = [self.store loadNormalizedPosition];
    CGRect safe = [self safeBoundsForTarget];
    CGFloat x = CGRectGetMinX(safe) + norm.x * CGRectGetWidth(safe);
    CGFloat y = CGRectGetMinY(safe) + norm.y * CGRectGetHeight(safe);
    CGPoint target = CGPointMake(x, y);
    if (fabs(self.targetView.center.x - target.x) > 0.5 ||
        fabs(self.targetView.center.y - target.y) > 0.5) {
        self.targetView.center = target;
    }
}

- (void)reclampToSafeArea {
    [self applyStoredPosition];
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    if (!self.targetView || !self.containerView) return;
    if (pan.state == UIGestureRecognizerStateBegan) {
        self.isDragging = YES;
        self.dragStartCenter = self.targetView.center;
        __weak typeof(self) weakSelf = self;
        [UIView animateWithDuration:0.10 animations:^{
            weakSelf.targetView.transform = CGAffineTransformMakeScale(0.94, 0.94);
            weakSelf.targetView.alpha = 1.0;
        }];
    } else if (pan.state == UIGestureRecognizerStateChanged) {
        CGPoint translation = [pan translationInView:self.containerView];
        CGPoint candidate = CGPointMake(self.dragStartCenter.x + translation.x,
                                        self.dragStartCenter.y + translation.y);
        self.targetView.center = [self clampCenter:candidate];
    } else if (pan.state == UIGestureRecognizerStateEnded ||
               pan.state == UIGestureRecognizerStateCancelled ||
               pan.state == UIGestureRecognizerStateFailed) {
        self.targetView.center = [self clampCenter:self.targetView.center];
        CGRect safe = [self safeBoundsForTarget];
        CGFloat nx = CGRectGetWidth(safe) > 0.0 ? (self.targetView.center.x - CGRectGetMinX(safe)) / CGRectGetWidth(safe) : 0.92;
        CGFloat ny = CGRectGetHeight(safe) > 0.0 ? (self.targetView.center.y - CGRectGetMinY(safe)) / CGRectGetHeight(safe) : 0.28;
        [self.store saveNormalizedPosition:CGPointMake(nx, ny)];
        self.isDragging = NO;
        __weak typeof(self) weakSelf = self;
        [UIView animateWithDuration:0.15 animations:^{
            weakSelf.targetView.transform = CGAffineTransformIdentity;
        }];
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU"
                                                message:[NSString stringWithFormat:@"GESTURE_STATE_CHANGED: pan=%ld isDragging=NO", (long)pan.state]];
    } else {
        self.isDragging = NO;
    }
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (tap.state != UIGestureRecognizerStateEnded) return;
    if (self.isDragging) {
        self.isDragging = NO;
        [[AdsDiagnosticLogger sharedLogger] logCategory:@"MENU" message:@"GESTURE_STATE_CHANGED: cleared stale isDragging on tap"];
    }
    __weak typeof(self) weakSelf = self;
    [UIView animateWithDuration:0.08 animations:^{
        weakSelf.targetView.transform = CGAffineTransformMakeScale(0.92, 0.92);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.12 animations:^{
            weakSelf.targetView.transform = CGAffineTransformIdentity;
        }];
    }];
    if (self.onTapped) self.onTapped();
}

@end
