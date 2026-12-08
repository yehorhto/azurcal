import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ---------------------------------------------------------------------------
// AzurCal design system: colours, type, radii, spacing.
// ---------------------------------------------------------------------------

/// Spacing (logical pixels).
class Sp {
  static const double page = 20;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 32;
}

/// Corner radii.
class Rd {
  static const double sm = 6;
  static const double base = 12; // DEFAULT
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double full = 999;
}

/// Motion.
class Mo {
  static const state = Duration(milliseconds: 120);
  static const enter = Duration(milliseconds: 220);
  static const exit = Duration(milliseconds: 150);
  static const stateCurve = Curves.easeOut;
  static const enterCurve = Cubic(0.2, 0, 0, 1);
}

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF00567B),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFF00709E),
  onPrimaryContainer: Color(0xFFD6ECFF),
  secondary: Color(0xFF885200),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFFFEEDF),
  onSecondaryContainer: Color(0xFF482900),
  tertiary: Color(0xFF764500),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFFEEE0),
  onTertiaryContainer: Color(0xFF492900),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  surface: Color(0xFFF7F9FE),
  onSurface: Color(0xFF181C1F),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF1F4F8),
  surfaceContainer: Color(0xFFEBEEF2),
  surfaceContainerHigh: Color(0xFFE6E8EC),
  surfaceContainerHighest: Color(0xFFE0E3E7),
  onSurfaceVariant: Color(0xFF40484E),
  outline: Color(0xFF70787F),
  outlineVariant: Color(0xFFBFC7D0),
  inverseSurface: Color(0xFF2D3134),
  onInverseSurface: Color(0xFFEEF1F5),
  inversePrimary: Color(0xFF86CFFF),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF86CFFF),
  onPrimary: Color(0xFF00344C),
  primaryContainer: Color(0xFF00709E),
  onPrimaryContainer: Color(0xFFD6ECFF),
  secondary: Color(0xFFFFB867),
  onSecondary: Color(0xFF482900),
  secondaryContainer: Color(0xFF673D00),
  onSecondaryContainer: Color(0xFFFFEEDF),
  tertiary: Color(0xFFFFB86C),
  onTertiary: Color(0xFF492900),
  tertiaryContainer: Color(0xFF5E3500),
  onTertiaryContainer: Color(0xFFFFEEE0),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF101417),
  onSurface: Color(0xFFE0E3E7),
  surfaceContainerLowest: Color(0xFF0B0F12),
  surfaceContainerLow: Color(0xFF181C1F),
  surfaceContainer: Color(0xFF1C2023),
  surfaceContainerHigh: Color(0xFF272A2E),
  surfaceContainerHighest: Color(0xFF313538),
  onSurfaceVariant: Color(0xFFBFC7D0),
  outline: Color(0xFF899299),
  outlineVariant: Color(0xFF40484E),
  inverseSurface: Color(0xFFE0E3E7),
  onInverseSurface: Color(0xFF2D3134),
  inversePrimary: Color(0xFF00658F),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
);

/// Extra tokens that do not exist in Material's ColorScheme.
@immutable
class AzurColors extends ThemeExtension<AzurColors> {
  final Color cmBg;
  final Color cmText;
  final Color tdBg;
  final Color tdText;
  const AzurColors({
    required this.cmBg,
    required this.cmText,
    required this.tdBg,
    required this.tdText,
  });

  static const light = AzurColors(
    cmBg: Color(0xFFE5F2FF),
    cmText: Color(0xFF00344C),
    tdBg: Color(0xFFFFEEDF),
    tdText: Color(0xFF482900),
  );
  static const dark = AzurColors(
    cmBg: Color(0xFF00709E),
    cmText: Color(0xFFD6ECFF),
    tdBg: Color(0xFF673D00),
    tdText: Color(0xFFFFEEDF),
  );

  @override
  AzurColors copyWith({Color? cmBg, Color? cmText, Color? tdBg, Color? tdText}) =>
      AzurColors(
        cmBg: cmBg ?? this.cmBg,
        cmText: cmText ?? this.cmText,
        tdBg: tdBg ?? this.tdBg,
        tdText: tdText ?? this.tdText,
      );

  @override
  AzurColors lerp(ThemeExtension<AzurColors>? other, double t) {
    if (other is! AzurColors) return this;
    return AzurColors(
      cmBg: Color.lerp(cmBg, other.cmBg, t)!,
      cmText: Color.lerp(cmText, other.cmText, t)!,
      tdBg: Color.lerp(tdBg, other.tdBg, t)!,
      tdText: Color.lerp(tdText, other.tdText, t)!,
    );
  }
}

extension AzurContext on BuildContext {
  ColorScheme get cs => Theme.of(this).colorScheme;
  AzurColors get az => Theme.of(this).extension<AzurColors>()!;
}

/// Type scale. Plus Jakarta Sans for headings, Inter for body and labels,
/// JetBrains Mono for times.
class T {
  static TextStyle _jakarta(double size, double height, FontWeight w,
      {double ls = 0}) =>
      GoogleFonts.plusJakartaSans(
          fontSize: size, height: height / size, fontWeight: w, letterSpacing: ls);
  static TextStyle _inter(double size, double height, FontWeight w,
      {double ls = 0}) =>
      GoogleFonts.inter(
          fontSize: size, height: height / size, fontWeight: w, letterSpacing: ls);
  static TextStyle _mono(double size, double height, FontWeight w) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        height: height / size,
        fontWeight: w,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle displayLg = _jakarta(30, 36, FontWeight.w700, ls: -0.4);
  static TextStyle headlineLg = _jakarta(23, 29, FontWeight.w700);
  static TextStyle headlineMd = _jakarta(19, 25, FontWeight.w600);
  static TextStyle titleMd = _jakarta(17, 23, FontWeight.w600);
  static TextStyle bodyMd = _inter(15, 21, FontWeight.w400);
  static TextStyle bodySm = _inter(13, 17, FontWeight.w500);
  static TextStyle labelLg = _inter(15, 21, FontWeight.w600);
  static TextStyle labelSm = _inter(12, 15, FontWeight.w600, ls: 0.3);
  static TextStyle monoMd = _mono(14, 19, FontWeight.w600);
  static TextStyle monoSm = _mono(12, 17, FontWeight.w500);
}

ThemeData azurTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = dark ? _darkScheme : _lightScheme;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [dark ? AzurColors.dark : AzurColors.light],
  );
  // Only the font family comes from google_fonts, so this works whichever
  // TextTheme type the package was built against.
  final textTheme = base.textTheme.apply(
    fontFamily: GoogleFonts.inter().fontFamily,
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  return base.copyWith(
    textTheme: textTheme,
    splashFactory: InkRipple.splashFactory,
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Rd.md),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.xl)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.xl)),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.xl)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: T.bodyMd.copyWith(color: scheme.onInverseSurface),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.base)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: Sp.md, vertical: Sp.md),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Rd.base),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Rd.base),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Rd.base),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

/// 36 px round button on surface-container-low (refresh, more, close, back).
class CircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;
  const CircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surfaceContainerLow,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: iconSize,
              color: onPressed == null ? c.outline : c.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small rounded chip: CM / TD / NOW / TODAY.
class Chip2 extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final bool strong;
  const Chip2(
      this.label, {
        super.key,
        required this.background,
        required this.foreground,
        this.strong = false,
      });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.sm, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Rd.full),
      ),
      child: Text(
        label,
        style: T.bodySm.copyWith(
          color: foreground,
          fontWeight: strong ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}

/// Primary pill button (full width by default).
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return SizedBox(
      width: expand ? double.infinity : null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          padding: const EdgeInsets.symmetric(
              horizontal: Sp.lg, vertical: Sp.md + 2),
          shape: const StadiumBorder(),
          textStyle: T.labelLg,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: Sp.sm),
            ],
            Flexible(child: Text(label)),
          ],
        ),
      ),
    );
  }
}

/// Secondary pill button (tonal).
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool expand;
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    final dark = c.brightness == Brightness.dark;
    return SizedBox(
      width: expand ? double.infinity : null,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor:
          dark ? c.surfaceContainer : c.surfaceContainerLowest,
          foregroundColor: c.primary,
          padding: const EdgeInsets.symmetric(
              horizontal: Sp.lg, vertical: Sp.md),
          shape: const StadiumBorder(),
          textStyle: T.labelLg,
        ),
        child: Text(label),
      ),
    );
  }
}