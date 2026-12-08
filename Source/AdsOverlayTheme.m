#import "AdsOverlayTheme.h"

static NSString *const kAdsThemeModeKey = @"com.heallios.adscontrol.themeMode";

@implementation AdsOverlayTheme

+ (AdsThemeMode)currentThemeMode {
    NSInteger raw = [[NSUserDefaults standardUserDefaults] integerForKey:kAdsThemeModeKey];
    return (raw == AdsThemeModeLight) ? AdsThemeModeLight : AdsThemeModeDark;
}

+ (void)setCurrentThemeMode:(AdsThemeMode)mode {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:(mode == AdsThemeModeLight ? AdsThemeModeLight : AdsThemeModeDark) forKey:kAdsThemeModeKey];
    [defaults synchronize];
}

+ (BOOL)isDarkMode {
    return ([self currentThemeMode] == AdsThemeModeDark);
}

+ (UIColor *)panelBackgroundColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.043 green:0.043 blue:0.047 alpha:0.96]   // #0B0B0C
        : [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:0.97];  // #FFFFFF
}

+ (UIColor *)cardBackgroundColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.078 green:0.078 blue:0.086 alpha:0.98]   // #141416
        : [UIColor colorWithRed:0.949 green:0.949 blue:0.957 alpha:0.98];  // #F2F2F4
}

+ (UIColor *)surfaceElevatedColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.114 green:0.114 blue:0.125 alpha:1.0]    // #1D1D20
        : [UIColor colorWithRed:0.902 green:0.902 blue:0.918 alpha:1.0];   // #E6E6EA
}

+ (UIColor *)launcherBackgroundColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.043 green:0.043 blue:0.047 alpha:0.98]   // #0B0B0C
        : [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:0.98];  // #FFFFFF
}

+ (UIColor *)borderColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.180 green:0.180 blue:0.196 alpha:1.0]    // #2E2E32
        : [UIColor colorWithRed:0.816 green:0.816 blue:0.839 alpha:1.0];   // #D0D0D6
}

+ (UIColor *)accentColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:1.0]    // #FFFFFF
        : [UIColor colorWithRed:0.067 green:0.067 blue:0.075 alpha:1.0];   // #111113
}

+ (UIColor *)switchOnTintColor {
    return [self accentColor];
}

+ (UIColor *)switchThumbColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.067 green:0.067 blue:0.075 alpha:1.0]    // #111113
        : [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:1.0];   // #FFFFFF
}

+ (UIColor *)statusActiveColor {
    return [self textPrimaryColor];
}

+ (UIColor *)statusInactiveColor {
    return [self textSecondaryColor];
}

+ (UIColor *)statusUnavailableColor {
    return [self textSecondaryColor];
}

+ (UIColor *)textPrimaryColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:1.0]    // #FFFFFF
        : [UIColor colorWithRed:0.067 green:0.067 blue:0.075 alpha:1.0];   // #111113
}

+ (UIColor *)textSecondaryColor {
    return [self isDarkMode]
        ? [UIColor colorWithRed:0.627 green:0.627 blue:0.659 alpha:1.0]    // #A0A0A8
        : [UIColor colorWithRed:0.361 green:0.361 blue:0.400 alpha:1.0];   // #5C5C66
}

@end
