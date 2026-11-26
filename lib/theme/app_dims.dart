/// Radii, spacing and shadow tokens. Design is flat: hairline borders on
/// white cards; only primary buttons carry a glow.
abstract final class AppDims {
  // Border radii
  static const card = 20.0;
  static const input = 14.0;
  static const chip = 12.0;
  static const badge = 8.0;
  static const photo = 14.0;
  static const pill = 999.0;

  // Spacing scale
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;

  static const pagePadding = xl; // horizontal screen padding
  static const cardPadding = lg;
  static const sectionGap = xxl;
  static const gridGap = md;

  static const minTapTarget = 44.0;

  static const fontFamily = 'Inter';
}
