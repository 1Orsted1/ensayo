import 'package:ensayo/domain/theme/selected_theme.dart';
import 'package:ensayo/domain/theme/i_personalized_theme.dart';
import 'package:ensayo/presentation/theme/ensayo_tokens.dart';
import 'package:ensayo/presentation/theme/extensions/custom_card_style.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

// ---------------------------------------------------------------------------
// ENSAYO — Light Theme (V2, Material 3 Expressive)
// Forest green actions on pale green tonal surfaces, with amber kept for
// streaks and milestones. Mirror every structural change in the dark theme.
// ---------------------------------------------------------------------------

@Named(kLight)
@Injectable(as: IPersonalizedTheme)
class EnsayoThemeLight implements IPersonalizedTheme {
  final colorScheme = const ColorScheme.light(
    primary: Color(0xFF174B40),
    onPrimary: Color(0xFFF9FBF8),
    primaryContainer: Color(0xFFA6D5C7),
    onPrimaryContainer: Color(0xFF174B40),

    secondary: Color(0xFF607B72),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE2ECE7),
    onSecondaryContainer: Color(0xFF204D45),

    // Amber highlight: streaks, milestones, today's marker. Use sparingly.
    tertiary: Color(0xFF7A5900),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFD966),
    onTertiaryContainer: Color(0xFF3D2C00),

    // Same in both modes: decorative amber shapes and badges.
    tertiaryFixed: Color(0xFFFFDF8E),
    tertiaryFixedDim: Color(0xFFF5C451),
    onTertiaryFixed: Color(0xFF261A00),
    onTertiaryFixedVariant: Color(0xFF5B4300),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF852221),

    surface: Color(0xFFF9FBF8),
    onSurface: Color(0xFF204D45),
    surfaceDim: Color(0xFFE2ECE7),
    surfaceBright: Color(0xFFF9FBF8),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F7F5),
    surfaceContainer: Color(0xFFEDF3F0),
    surfaceContainerHigh: Color(0xFFE2ECE7),
    surfaceContainerHighest: Color(0xFFD3E1DA),
    // Darker than the Pencil token (#607B72) so small muted text meets AA
    // on every surface tier.
    onSurfaceVariant: Color(0xFF506A62),

    outline: Color(0xFF8AA39A),
    outlineVariant: Color(0xFFD3E1DA),

    inverseSurface: Color(0xFF174B40),
    onInverseSurface: Color(0xFFF9FBF8),
    inversePrimary: Color(0xFFA6D5C7),

    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  @override
  ThemeData getTheme() {
    final textTheme = ensayoTextTheme(colorScheme);
    const pill = StadiumBorder();
    final buttonText = WidgetStatePropertyAll(
      textTheme.labelLarge!.copyWith(fontSize: 16),
    );
    const buttonPadding = WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    );
    final disabledFill = colorScheme.onSurface.withValues(alpha: 0.12);
    final disabledText = colorScheme.onSurface.withValues(alpha: 0.38);

    WidgetStateProperty<Color?> fill(Color enabled) =>
        WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? disabledFill : enabled,
        );
    WidgetStateProperty<Color?> ink(Color enabled) =>
        WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? disabledText : enabled,
        );

    final filledButtonStyle = ButtonStyle(
      backgroundColor: fill(colorScheme.primary),
      foregroundColor: ink(colorScheme.onPrimary),
      elevation: const WidgetStatePropertyAll(0),
      padding: buttonPadding,
      minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
      shape: const WidgetStatePropertyAll(pill),
      textStyle: buttonText,
    );

    OutlineInputBorder fieldBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.large),
          borderSide: BorderSide(color: color, width: width),
        );

    final customCardStyle = CustomCardStyle(
      backgroundColor: colorScheme.primary,
      titleStyle: textTheme.headlineLarge!.copyWith(
        color: colorScheme.onPrimary,
      ),
      subtitleStyle: textTheme.bodyLarge!.copyWith(
        color: colorScheme.onPrimary,
      ),
      buttonStyle: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.onPrimaryContainer,
        backgroundColor: colorScheme.primaryContainer,
        side: BorderSide.none,
        minimumSize: const Size(64, 64),
        padding: const EdgeInsets.symmetric(horizontal: 26),
        textStyle: textTheme.titleLarge!.copyWith(
          fontFamily: EnsayoFonts.ui,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.largeIncreased),
        ),
      ),
      padding: const EdgeInsets.all(EnsayoSpacing.xxl),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(EnsayoRadius.hero),
        topRight: Radius.circular(EnsayoRadius.hero),
        bottomRight: Radius.circular(EnsayoRadius.hero),
        bottomLeft: Radius.circular(EnsayoRadius.large),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: EnsayoFonts.ui,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        actionsIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
      ),

      // Tonal cards: depth comes from the container tier, not shadows.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.extraLarge),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
      ),

      filledButtonTheme: FilledButtonThemeData(style: filledButtonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(style: filledButtonStyle),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: ink(colorScheme.onSurfaceVariant),
          side: WidgetStateProperty.resolveWith(
            (s) => BorderSide(
              color: s.contains(WidgetState.disabled)
                  ? disabledFill
                  : colorScheme.outlineVariant,
            ),
          ),
          padding: buttonPadding,
          minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: buttonText,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: ink(colorScheme.primary),
          shape: const WidgetStatePropertyAll(pill),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: ink(colorScheme.onSurfaceVariant),
          shape: const WidgetStatePropertyAll(pill),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: 1,
        focusElevation: 1,
        hoverElevation: 2,
        highlightElevation: 1,
        extendedTextStyle: textTheme.titleMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.largeIncreased),
        ),
      ),

      // Outlined fields with a floating label, as in the V2 piece form.
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: fieldBorder(colorScheme.outline, 1),
        enabledBorder: fieldBorder(colorScheme.outline, 1),
        focusedBorder: fieldBorder(colorScheme.primary, 2),
        errorBorder: fieldBorder(colorScheme.error, 1),
        focusedErrorBorder: fieldBorder(colorScheme.error, 2),
        disabledBorder: fieldBorder(disabledFill, 1),
        labelStyle: textTheme.bodyLarge!.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => textTheme.bodySmall!.copyWith(
            color: s.contains(WidgetState.error)
                ? colorScheme.error
                : s.contains(WidgetState.focused)
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
        hintStyle: textTheme.bodyLarge!.copyWith(color: colorScheme.outline),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall!.copyWith(color: colorScheme.error),
        // Long localized hints and errors wrap instead of clipping.
        hintMaxLines: 2,
        errorMaxLines: 3,
        helperMaxLines: 3,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: EnsayoSpacing.md,
          vertical: EnsayoSpacing.md,
        ),
      ),

      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.secondaryContainer
              : Colors.transparent,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: colorScheme.outlineVariant),
        ),
        // Plain styles: a WidgetStateTextStyle loses its font when chips
        // merge it. FilterChip ignores secondaryLabelStyle, so the base label
        // must read well on both the outlined and the selected fill.
        labelStyle: textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w500,
          color: colorScheme.onSecondaryContainer,
        ),
        checkmarkColor: colorScheme.onSecondaryContainer,
        iconTheme: IconThemeData(color: colorScheme.primary, size: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.small),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
        indicatorShape: pill,
        height: 80,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected)
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? textTheme.labelMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                )
              : textTheme.labelMedium!.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedItemColor: colorScheme.onSecondaryContainer,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: textTheme.labelMedium,
        unselectedLabelStyle: textTheme.labelMedium,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.extraLarge),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium!.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        modalBackgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        dragHandleColor: colorScheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(EnsayoRadius.extraLarge),
          ),
        ),
      ),

      sliderTheme: SliderThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.secondaryContainer,
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.1),
        valueIndicatorColor: colorScheme.inverseSurface,
        valueIndicatorTextStyle: textTheme.labelLarge!.copyWith(
          color: colorScheme.onInverseSurface,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: colorScheme.primary,
        linearTrackColor: colorScheme.secondaryContainer,
        circularTrackColor: colorScheme.secondaryContainer,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? colorScheme.primary : null,
        ),
        checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium!.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: EnsayoSpacing.lg,
          vertical: EnsayoSpacing.xs,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant, size: 24),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium!.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EnsayoRadius.medium),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      extensions: [customCardStyle],
    );
  }
}
