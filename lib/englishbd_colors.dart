import 'package:material_ui/material_ui.dart';

// EnglishBD shared Theme A, converted from OKLCH to sRGB.
// Source blob: 8511b25667018271c21526b1767c9d38047b9a95.
class EnglishBdColors {
  const EnglishBdColors._({
    required this.canvas,
    required this.ink,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.muted,
    required this.onMuted,
    required this.accent,
    required this.onAccent,
    required this.error,
    required this.onError,
    required this.border,
  });

  final Color canvas;
  final Color ink;
  final Color card;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color muted;
  final Color onMuted;
  final Color accent;
  final Color onAccent;
  final Color error;
  final Color onError;
  final Color border;

  static const light = EnglishBdColors._(
    canvas: Color(0xfff3f2ed),
    ink: Color(0xff242e2b),
    card: Color(0xfffefdfb),
    primary: Color(0xff1f7969),
    onPrimary: Color(0xfffcfcfa),
    secondary: Color(0xffeae8e1),
    onSecondary: Color(0xff13594d),
    muted: Color(0xffeae8e1),
    onMuted: Color(0xff6d7b77),
    accent: Color(0xffd5eee7),
    onAccent: Color(0xff13594d),
    error: Color(0xffe7000b),
    onError: Color(0xfffafafa),
    border: Color(0xffe1ded5),
  );

  static const dark = EnglishBdColors._(
    canvas: Color(0xff121d1a),
    ink: Color(0xffe6edeb),
    card: Color(0xff1b2724),
    primary: Color(0xff61b7a2),
    onPrimary: Color(0xff0e241f),
    secondary: Color(0xff283330),
    onSecondary: Color(0xffe6edeb),
    muted: Color(0xff283330),
    onMuted: Color(0xff909f9b),
    accent: Color(0xff273d37),
    onAccent: Color(0xffe6edeb),
    error: Color(0xffff6467),
    onError: Color(0xfffafafa),
    border: Color(0x1affffff),
  );
}
