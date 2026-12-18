import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/app_background.dart';
import 'colors.dart';
import 'typography.dart';

/// Shared shape and size values for the Vidhigya design system.
class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Standard button height used by every button theme.
const double kButtonHeight = 48;

/// The Vidhigya Material 3 colour scheme, built from [AppColors].
const ColorScheme vidhigyaColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.primaryLight,
  onPrimaryContainer: AppColors.primaryText,
  secondary: AppColors.secondary,
  onSecondary: AppColors.white,
  secondaryContainer: AppColors.secondaryLight,
  onSecondaryContainer: AppColors.secondary,
  tertiary: AppColors.secondaryMid,
  onTertiary: AppColors.white,
  tertiaryContainer: AppColors.secondarySoft,
  onTertiaryContainer: AppColors.secondaryDark,
  error: AppColors.error,
  onError: AppColors.white,
  errorContainer: AppColors.errorLight,
  onErrorContainer: AppColors.errorDark,
  surface: AppColors.surface,
  onSurface: AppColors.textPrimary,
  onSurfaceVariant: AppColors.textSecondary,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.surfaceAlt,
  surfaceContainer: AppColors.surfaceAlt,
  surfaceContainerHigh: AppColors.surfaceMuted,
  surfaceContainerHighest: AppColors.surfaceMuted,
  outline: AppColors.borderStrong,
  outlineVariant: AppColors.border,
  shadow: AppColors.shadow,
  scrim: Color(0x99000000),
  inverseSurface: AppColors.textPrimary,
  onInverseSurface: AppColors.white,
  inversePrimary: AppColors.primarySoft,
  surfaceTint: Colors.transparent,
);

ThemeData buildLightTheme() {
  const scheme = vidhigyaColorScheme;
  final roundedMd = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
  );
  const buttonText = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    primaryColor: AppColors.primary,
    // Transparent: every page route paints AppBackground underneath.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: AppColors.background,
    splashColor: AppColors.primary.withValues(alpha: 0.10),
    highlightColor: AppColors.primary.withValues(alpha: 0.06),
    focusColor: AppColors.primary.withValues(alpha: 0.12),
    hoverColor: AppColors.primary.withValues(alpha: 0.05),
    disabledColor: AppColors.textDisabled,
    dividerColor: AppColors.border,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: BackgroundPageTransitionsBuilder(
          PredictiveBackPageTransitionsBuilder(),
        ),
        TargetPlatform.iOS: BackgroundPageTransitionsBuilder(
          CupertinoPageTransitionsBuilder(),
        ),
      },
    ),
    fontFamily: GoogleFonts.inter().fontFamily,
    textTheme: AppTypography.build(),
    iconTheme: const IconThemeData(color: AppColors.textPrimary),
    primaryIconTheme: const IconThemeData(color: AppColors.white),

    // ── App bar ────────────────────────────────────────────────────────────
    // Transparent so the AppBackground circles show behind app bars.
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),

    // ── Buttons ────────────────────────────────────────────────────────────
    // Primary: orange with white bold label.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.surfaceMuted,
        disabledForegroundColor: AppColors.textDisabled,
        minimumSize: const Size.fromHeight(kButtonHeight),
        shape: roundedMd,
        textStyle: buttonText,
      ).copyWith(overlayColor: _pressedOverlay(AppColors.primaryDark)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.surfaceMuted,
        disabledForegroundColor: AppColors.textDisabled,
        elevation: 0,
        shadowColor: AppColors.primaryShadow,
        shape: roundedMd,
        textStyle: buttonText,
      ).copyWith(overlayColor: _pressedOverlay(AppColors.primaryDark)),
    ),
    // Outlined: purple border and label on white.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondary,
        backgroundColor: AppColors.white,
        disabledForegroundColor: AppColors.textDisabled,
        minimumSize: const Size.fromHeight(kButtonHeight),
        side: const BorderSide(color: AppColors.secondary, width: 1.2),
        shape: roundedMd,
        textStyle: buttonText,
      ),
    ),
    // Text buttons and links: accessible orange.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryText,
        disabledForegroundColor: AppColors.textDisabled,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.textPrimary),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 2,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.secondary
              : AppColors.white,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.white
              : AppColors.textPrimary,
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.borderStrong),
        ),
      ),
    ),

    // ── Inputs ─────────────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.textHint),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      floatingLabelStyle: const TextStyle(color: AppColors.primaryText),
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
      errorStyle: const TextStyle(color: AppColors.error),
      border: inputBorder(AppColors.border),
      enabledBorder: inputBorder(AppColors.border),
      disabledBorder: inputBorder(AppColors.divider),
      focusedBorder: inputBorder(AppColors.primary, 1.5),
      errorBorder: inputBorder(AppColors.error),
      focusedErrorBorder: inputBorder(AppColors.error, 1.5),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primary.withValues(alpha: 0.25),
      selectionHandleColor: AppColors.primary,
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceAlt,
        border: inputBorder(AppColors.border),
      ),
      menuStyle: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.white),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: roundedMd,
      textStyle: const TextStyle(color: AppColors.textPrimary),
    ),

    // ── Selection controls ─────────────────────────────────────────────────
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.white),
      side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.borderStrong,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.white
            : AppColors.textHint,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.surfaceMuted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.borderStrong,
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.primarySoft,
      thumbColor: AppColors.primary,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.primaryLight,
      circularTrackColor: AppColors.primaryLight,
    ),

    // ── Chips, badges, tooltips ────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.secondaryLight,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.surfaceMuted,
      checkmarkColor: AppColors.white,
      labelStyle: const TextStyle(
        color: AppColors.secondary,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      side: BorderSide.none,
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: AppColors.primary,
      textColor: AppColors.white,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      textStyle: const TextStyle(color: AppColors.white, fontSize: 12),
    ),

    // ── Surfaces ───────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.shadowSoft,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      contentTextStyle: GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.textBody,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.background,
      dragHandleColor: AppColors.borderStrong,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: const TextStyle(color: AppColors.white),
      actionTextColor: AppColors.primarySoft,
      behavior: SnackBarBehavior.floating,
      shape: roundedMd,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.secondary,
      textColor: AppColors.textPrimary,
      selectedColor: AppColors.primaryText,
      selectedTileColor: AppColors.primaryLight,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: AppColors.secondary,
      collapsedIconColor: AppColors.textSecondary,
      textColor: AppColors.textPrimary,
      collapsedTextColor: AppColors.textPrimary,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      space: 1,
      thickness: 1,
    ),

    // ── Navigation ─────────────────────────────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primaryLight,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected)
              ? AppColors.primaryText
              : AppColors.textSecondary,
        ),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.white,
      indicatorColor: AppColors.primaryLight,
      selectedIconTheme: IconThemeData(color: AppColors.primary),
      unselectedIconTheme: IconThemeData(color: AppColors.textSecondary),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppColors.primaryText,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primary,
      dividerColor: AppColors.border,
    ),
  );
}

/// Darker overlay while a filled button is pressed.
WidgetStateProperty<Color?> _pressedOverlay(Color color) =>
    WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.pressed)
          ? color.withValues(alpha: 0.35)
          : null,
    );
