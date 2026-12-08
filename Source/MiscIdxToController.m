#import "MiscIdxToController.h"
#import "AdsDiagnosticLogger.h"

static const NSInteger kMiscMinSeatIdx = 1;
static const NSInteger kMiscMaxSeatIdx = 16;

@interface MiscIdxToController ()
@property (nonatomic, assign, readwrite) NSInteger seatIdxTo;
@end

@implementation MiscIdxToController

- (instancetype)init {
    self = [super init];
    if (self) {
        _seatIdxTo = 1;
    }
    return self;
}

- (NSInteger)updateSeatIdxTo:(NSInteger)seatIdxTo {
    NSInteger clamped = MIN(MAX(seatIdxTo, kMiscMinSeatIdx), kMiscMaxSeatIdx);
    self.seatIdxTo = clamped;
    [[AdsDiagnosticLogger sharedLogger] logCategory:@"MISC" message:[NSString stringWithFormat:@"IdxTo (seatIdxTo) = %ld", (long)clamped]];
    return clamped;
}

@end
