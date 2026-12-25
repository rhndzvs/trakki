import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:trakki/app/theme/app_text_styles.dart';

/// Every bundled weight of the app font, as an asset path.
const List<String> appFontFiles = [
  'assets/fonts/PlusJakartaSans-Regular.ttf',
  'assets/fonts/PlusJakartaSans-Medium.ttf',
  'assets/fonts/PlusJakartaSans-SemiBold.ttf',
  'assets/fonts/PlusJakartaSans-Bold.ttf',
  'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
];

/// Tests normally draw every letter as a full square. Call this in
/// `setUpAll` when a test checks what fits.
Future<void> loadAppFonts() async {
  final loader = FontLoader(AppTextStyles.fontFamily);
  for (final file in appFontFiles) {
    loader.addFont(rootBundle.load(file));
  }
  await loader.load();
}
