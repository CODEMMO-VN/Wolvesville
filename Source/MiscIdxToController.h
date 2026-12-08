#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MiscIdxToController : NSObject

@property (nonatomic, assign, readonly) NSInteger seatIdxTo;

- (NSInteger)updateSeatIdxTo:(NSInteger)seatIdxTo;

@end

NS_ASSUME_NONNULL_END
