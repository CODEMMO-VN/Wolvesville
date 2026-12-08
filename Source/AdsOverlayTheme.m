#import "AdsOverlayTheme.h"

@implementation AdsOverlayTheme

+ (UIColor *)panelBackgroundColor {
    return [UIColor colorWithRed:0.043 green:0.043 blue:0.051 alpha:0.95]; // #0B0B0D
}

+ (UIColor *)cardBackgroundColor {
    return [UIColor colorWithRed:0.078 green:0.078 blue:0.090 alpha:1.0]; // #141417
}

+ (UIColor *)launcherBackgroundColor {
    return [UIColor colorWithRed:0.060 green:0.060 blue:0.070 alpha:0.96]; // #0F0F12
}

+ (UIColor *)accentCyanColor {
    return [UIColor colorWithWhite:0.94 alpha:1.0]; // Monochrome White/Silver accent
}

+ (UIColor *)accentGoldColor {
    return [UIColor colorWithWhite:0.78 alpha:1.0]; // Monochrome Muted Silver
}

+ (UIColor *)statusActiveColor {
    return [UIColor colorWithWhite:1.0 alpha:1.0]; // Pure White
}

+ (UIColor *)statusInactiveColor {
    return [UIColor colorWithWhite:0.55 alpha:1.0]; // Mid Gray
}

+ (UIColor *)statusUnavailableColor {
    return [UIColor colorWithWhite:0.38 alpha:1.0]; // Dark Gray
}

+ (UIColor *)textPrimaryColor {
    return [UIColor colorWithWhite:0.98 alpha:1.0]; // #FAFAFA
}

+ (UIColor *)textSecondaryColor {
    return [UIColor colorWithWhite:0.58 alpha:1.0]; // #949494
}

@end
