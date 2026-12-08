#import <Foundation/Foundation.h>
#import "HiddenRolesModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface RoleDataValidator : NSObject

@property (nonatomic, assign) NSTimeInterval maxAgeSeconds;

- (instancetype)initWithMaxAgeSeconds:(NSTimeInterval)maxAgeSeconds;
- (HiddenRolePlayerRecord *)validateRecord:(HiddenRolePlayerRecord *)record
                           expectedMatchId:(NSString *)expectedMatchId
                                       now:(NSDate *)now;

@end

NS_ASSUME_NONNULL_END
