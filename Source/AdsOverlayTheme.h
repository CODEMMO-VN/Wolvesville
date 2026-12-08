#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AdsThemeMode) {
    AdsThemeModeDark = 0,
    AdsThemeModeLight = 1
};

@interface AdsOverlayTheme : NSObject

+ (AdsThemeMode)currentThemeMode;
+ (void)setCurrentThemeMode:(AdsThemeMode)mode;
+ (BOOL)isDarkMode;

+ (UIColor *)panelBackgroundColor;
+ (UIColor *)cardBackgroundColor;
+ (UIColor *)surfaceElevatedColor;
+ (UIColor *)launcherBackgroundColor;
+ (UIColor *)borderColor;
+ (UIColor *)accentColor;
+ (UIColor *)switchOnTintColor;
+ (UIColor *)switchThumbColor;
+ (UIColor *)statusActiveColor;
+ (UIColor *)statusInactiveColor;
+ (UIColor *)statusUnavailableColor;
+ (UIColor *)textPrimaryColor;
+ (UIColor *)textSecondaryColor;

@end

NS_ASSUME_NONNULL_END
