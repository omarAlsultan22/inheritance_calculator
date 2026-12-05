mixin InheritanceShares {
  // البسط (للقسمة على 1)
  static const double one = 1.0;
  static const double half = 0.5;
  static const double quarter = 0.25;
  static const double thirtySecond = 0.08;
  static const double oneEighth = 1.0 / 8.0;

  // المقامات (للقسمة على أرقام أخرى)
  static const double tow = 2.0;
  static const double three = 3.0;
  static const double six = 6.0;

  // كسور مشتقة
  static const double oneThird = one / three;   // 1/3
  static const double twoThirds = 2.0 / three;  // 2/3
  static const double oneSixth = one / six;     // 1/6
}