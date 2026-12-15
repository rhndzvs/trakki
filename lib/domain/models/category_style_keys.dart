/// Icon and color keys a category can use. Categories store these keys, never
/// icon code points or color values, so they survive package updates.
/// Mapping keys to real icons and colors happens in the UI layer.
abstract final class CategoryIconKeys {
  static const String wallet = 'wallet';
  static const String piggyBank = 'piggyBank';
  static const String bus = 'bus';
  static const String car = 'car';
  static const String forkKnife = 'forkKnife';
  static const String shoppingBag = 'shoppingBag';
  static const String heart = 'heart';
  static const String house = 'house';
  static const String gift = 'gift';
  static const String gameController = 'gameController';
  static const String firstAid = 'firstAid';
  static const String graduationCap = 'graduationCap';
  static const String phone = 'phone';
  static const String coffee = 'coffee';
  static const String airplane = 'airplane';
  static const String dotsThree = 'dotsThree';

  static const List<String> all = [
    wallet,
    piggyBank,
    bus,
    car,
    forkKnife,
    shoppingBag,
    heart,
    house,
    gift,
    gameController,
    firstAid,
    graduationCap,
    phone,
    coffee,
    airplane,
    dotsThree,
  ];
}

abstract final class CategoryColorKeys {
  static const String pink = 'pink';
  static const String peach = 'peach';
  static const String plum = 'plum';
  static const String lilac = 'lilac';
  static const String teal = 'teal';
  static const String gold = 'gold';
  static const String sky = 'sky';
  static const String sage = 'sage';

  static const List<String> all = [
    pink,
    peach,
    plum,
    lilac,
    teal,
    gold,
    sky,
    sage,
  ];
}
