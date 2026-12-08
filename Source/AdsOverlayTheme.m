#import "AdsOverlayTheme.h"

@implementation AdsOverlayTheme

+ (UIColor *)panelBackgroundColor {
    return [UIColor colorWithRed:0.051 green:0.067 blue:0.098 alpha:0.94]; // #0D1119
}

+ (UIColor *)cardBackgroundColor {
    return [UIColor colorWithRed:0.086 green:0.114 blue:0.165 alpha:0.92]; // #161D2A
}

+ (UIColor *)launcherBackgroundColor {
    return [UIColor colorWithRed:0.051 green:0.067 blue:0.098 alpha:0.96]; // #0D1119
}

+ (UIColor *)accentCyanColor {
    return [UIColor colorWithRed:0.0 green:0.898 blue:1.0 alpha:1.0]; // #00E5FF
}

+ (UIColor *)accentGoldColor {
    return [UIColor colorWithRed:0.961 green:0.769 blue:0.318 alpha:1.0]; // #F5C451
}

+ (UIColor *)statusActiveColor {
    return [UIColor colorWithRed:0.180 green:0.835 blue:0.451 alpha:1.0]; // #2ED573
}

+ (UIColor *)statusInactiveColor {
    return [UIColor colorWithRed:0.961 green:0.769 blue:0.318 alpha:1.0]; // #F5C451
}

+ (UIColor *)statusUnavailableColor {
    return [UIColor colorWithRed:0.922 green:0.341 blue:0.341 alpha:1.0]; // #EB5757
}

+ (UIColor *)textPrimaryColor {
    return [UIColor colorWithRed:0.945 green:0.961 blue:0.980 alpha:1.0];
}

+ (UIColor *)textSecondaryColor {
    return [UIColor colorWithRed:0.620 green:0.682 blue:0.773 alpha:1.0];
}

@end
