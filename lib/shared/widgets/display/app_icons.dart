import 'package:material_ui/material_ui.dart';

import '../../../domain/models/account.dart';
import '../../../domain/models/category_style_keys.dart';

/// Every Phosphor icon the app uses (DESIGN.md section 7).
///
/// Why not `PhosphorIconsRegular.x`: phosphor_flutter 2.1.0 (the latest
/// release) subclasses `IconData`, which Flutter 3.50 made a final class, so
/// importing the package's Dart code no longer compiles. The package still
/// bundles the Phosphor fonts, so these are plain [IconData] constants that
/// point at those fonts, with the same code points the package uses. When a
/// fixed phosphor_flutter ships, this file can switch back to it and no
/// widget has to change.
///
/// Use the plain names (Regular weight) everywhere, and the `...Fill` names
/// only for the active navigation tab and the selected check mark.
abstract final class AppIcons {
  static const String _package = 'phosphor_flutter';
  static const String _regular = 'PhosphorRegular';
  static const String _fill = 'PhosphorFill';

  // Navigation (DESIGN.md section 9).
  static const IconData chartPieSlice = IconData(
    0xe15a,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData houseFill = IconData(
    0xe2c2,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData wallet = IconData(
    0xe68a,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData walletFill = IconData(
    0xe68a,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData receipt = IconData(
    0xe3ec,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData receiptFill = IconData(
    0xe3ec,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData chartBar = IconData(
    0xe150,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData chartBarFill = IconData(
    0xe150,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );

  // Actions and controls.
  static const IconData plus = IconData(
    0xe3d4,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData minus = IconData(
    0xe32a,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData caretLeft = IconData(
    0xe138,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData caretRight = IconData(
    0xe13a,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData pencilSimple = IconData(
    0xe3b4,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData calculator = IconData(
    0xe538,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData calendarBlank = IconData(
    0xe10a,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData trash = IconData(
    0xe4a6,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// Back button on sub-screens.
  static const IconData arrowLeft = IconData(
    0xe058,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// From the first to the last day of a budget month.
  static const IconData arrowRight = IconData(
    0xe06c,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Drag handle on reorderable rows.
  static const IconData dotsSixVertical = IconData(
    0xeae2,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// The profile circle when there is no name.
  static const IconData user = IconData(
    0xe4c2,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData archive = IconData(
    0xe00c,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// Notifications, on Home.
  static const IconData bell = IconData(
    0xe0ce,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// Restore an archived item.
  static const IconData arrowCounterClockwise = IconData(
    0xe038,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// Settings, Data: back up, restore, and export.
  static const IconData uploadSimple = IconData(
    0xe4c0,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData downloadSimple = IconData(
    0xe20c,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData fileCsv = IconData(
    0xeb1c,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData caretDown = IconData(
    0xe136,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData caretUp = IconData(
    0xe13c,
    fontFamily: _regular,
    fontPackage: _package,
  );

  /// Income in transaction lists.
  static const IconData coins = IconData(
    0xe78e,
    fontFamily: _regular,
    fontPackage: _package,
  );
  static const IconData circle = IconData(
    0xe18a,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData squaresFour = IconData(
    0xe464,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  // Status (DESIGN.md section 11).
  static const IconData checkCircle = IconData(
    0xe184,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData checkCircleFill = IconData(
    0xe184,
    fontFamily: _fill,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData warning = IconData(
    0xe4e0,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData warningOctagon = IconData(
    0xe4e4,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData gauge = IconData(
    0xe628,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData trendDown = IconData(
    0xe4ac,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData trendUp = IconData(
    0xe4ae,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  // Category registry (CategoryIconKeys). Also used elsewhere in the UI.
  static const IconData piggyBank = IconData(
    0xea04,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData bus = IconData(
    0xe106,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData car = IconData(
    0xe112,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData forkKnife = IconData(
    0xe262,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData shoppingBag = IconData(
    0xe416,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData heart = IconData(
    0xe2a8,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData house = IconData(
    0xe2c2,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData gift = IconData(
    0xe276,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData gameController = IconData(
    0xe26e,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData firstAid = IconData(
    0xe56e,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData graduationCap = IconData(
    0xe62c,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData phone = IconData(
    0xe3b8,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData coffee = IconData(
    0xe1c2,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData airplane = IconData(
    0xe002,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData dotsThree = IconData(
    0xe1fe,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Category icon key (saved in the database) to icon.
  static const Map<String, IconData> categoryByKey = {
    CategoryIconKeys.wallet: wallet,
    CategoryIconKeys.piggyBank: piggyBank,
    CategoryIconKeys.bus: bus,
    CategoryIconKeys.car: car,
    CategoryIconKeys.forkKnife: forkKnife,
    CategoryIconKeys.shoppingBag: shoppingBag,
    CategoryIconKeys.heart: heart,
    CategoryIconKeys.house: house,
    CategoryIconKeys.gift: gift,
    CategoryIconKeys.gameController: gameController,
    CategoryIconKeys.firstAid: firstAid,
    CategoryIconKeys.graduationCap: graduationCap,
    CategoryIconKeys.phone: phone,
    CategoryIconKeys.coffee: coffee,
    CategoryIconKeys.airplane: airplane,
    CategoryIconKeys.dotsThree: dotsThree,
  };

  /// Falls back to [dotsThree] so a stale or unknown key never crashes.
  static IconData forCategoryKey(String key) => categoryByKey[key] ?? dotsThree;

  // Accounts (PRD 6.16).
  static const IconData money = IconData(
    0xe588,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData bank = IconData(
    0xe0b4,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData deviceMobile = IconData(
    0xe1e0,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData creditCard = IconData(
    0xe1d2,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );
  static const IconData arrowsLeftRight = IconData(
    0xe0a0,
    fontFamily: _regular,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Icons for the saved account icon keys ([AccountIconKeys]).
  static const Map<String, IconData> accountByKey = {
    AccountIconKeys.wallet: wallet,
    AccountIconKeys.money: money,
    AccountIconKeys.bank: bank,
    AccountIconKeys.deviceMobile: deviceMobile,
    AccountIconKeys.creditCard: creditCard,
    AccountIconKeys.piggyBank: piggyBank,
  };

  /// The icon for a saved account key. Unknown keys show a wallet.
  static IconData forAccountKey(String key) => accountByKey[key] ?? wallet;
}
