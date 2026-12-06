import '../../core/care_palette.dart';
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const bgTop = CarePalette.canvas;
  static const bgMid = CarePalette.wash;
  static const bgBottom = CarePalette.mint;

  static const white = Color(0xFFFFFFFF);
  static const black = CarePalette.navy;
  static const textPrimary = CarePalette.ink;
  static const textSecondary = CarePalette.muted;
  static const placeholder = CarePalette.hint;
  static const soft = CarePalette.wash;

  static const lavenderBg = CarePalette.mint;
  static const lavender = CarePalette.teal;

  static const blueBg = CarePalette.blueTint;
  static const blue = CarePalette.teal;

  static const greenBg = Color(0xFFDDF5EA);
  static const green = Color(0xFF2FB67C);
  static const greenText = Color(0xFF1E8E5E);

  static const yellowBg = Color(0xFFFFF1D6);
  static const yellow = Color(0xFFF5A524);
  static const yellowText = Color(0xFFB77700);

  static const redBg = Color(0xFFFDE3E5);
  static const red = Color(0xFFEF5560);
  static const redText = Color(0xFFB52E3A);

  static const navy = CarePalette.navy;
  static const avatarBg = CarePalette.avatar;
  static const dark = CarePalette.dark;
  static const line = CarePalette.line;
  static const toggleOff = CarePalette.disabled;

  static const onDarkSoft = Color(0x26FFFFFF);
}

class AppDecor {
  AppDecor._();

  static const background = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.bgTop, AppColors.bgMid, AppColors.bgBottom],
      stops: [0, 0.55, 1],
    ),
  );

  static const darkBackground = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.dark, AppColors.textPrimary],
    ),
  );

  static const pagePadding = EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24);
  static const bottomPadding = EdgeInsetsDirectional.fromSTEB(12, 0, 12, 8);
  static const cardPadding = EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14);
}

class AppText {
  AppText._();

  static const h1 = TextStyle(
      fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary);
  static const h2 = TextStyle(
      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static const label = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static const body = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary);
  static const caption = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary);
  static const section = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary);
  static const onDark = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.white);
  static const onDarkSoft = TextStyle(
      fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.placeholder);
}

class AppTheme {
  AppTheme._();

  static const _pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)));
  static const _radius20 = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      side: BorderSide(color: CarePalette.line));
  static const _buttonText = TextStyle(
      fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w600);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        primary: AppColors.black,
        onPrimary: AppColors.white,
        secondary: AppColors.lavender,
        primaryContainer: CarePalette.blueTint,
        onPrimaryContainer: CarePalette.navy,
        secondaryContainer: CarePalette.mint,
        onSecondaryContainer: CarePalette.teal,
        outline: CarePalette.line,
        onSurfaceVariant: CarePalette.muted,
        surface: AppColors.white,
        onSurface: AppColors.textPrimary,
        error: AppColors.red,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          fontFamily: 'Outfit',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        shape: _radius20,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.lavender,
        titleTextStyle: AppText.label,
        subtitleTextStyle: AppText.caption,
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.line, space: 1, thickness: 1),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.black,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.toggleOff,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: const Size(0, 50),
          elevation: 0,
          shape: _pill,
          textStyle: _buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AppColors.line),
          shape: _pill,
          textStyle: _buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.blue,
          minimumSize: const Size(44, 44),
          textStyle: _buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        hintStyle: const TextStyle(color: AppColors.placeholder, fontSize: 14),
        labelStyle:
            const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 13, 14, 13),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: CarePalette.line)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: CarePalette.line)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.soft,
        selectedColor: AppColors.black,
        disabledColor: AppColors.soft,
        showCheckmark: false,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12))),
        labelStyle: AppText.label,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.black
              : AppColors.toggleOff,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.black
              : AppColors.white,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.white),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? AppColors.black
                : AppColors.white,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? AppColors.white
                : AppColors.textPrimary,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.lavenderBg,
        elevation: 0,
        height: 64,
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(
              fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.lavender
                : AppColors.textSecondary,
          ),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.black,
        contentTextStyle:
            TextStyle(fontFamily: 'Outfit', color: AppColors.white),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.lavender),
    );
  }
}
