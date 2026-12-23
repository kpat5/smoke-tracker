/// Currencies a price can be in, most likely first, then by name.
///
/// Entries store only the [symbol], so every symbol must be unique (`A$`, not
/// `$`) and must not change. Lettered symbols end in a no-break space.
enum Currency {
  inr('₹', 'Indian rupee'),
  usd(r'$', 'US dollar'),
  eur('€', 'Euro'),
  gbp('£', 'British pound'),
  aud(r'A$', 'Australian dollar'),
  bdt('৳', 'Bangladeshi taka'),
  brl(r'R$', 'Brazilian real'),
  cad(r'C$', 'Canadian dollar'),
  cny('CN¥', 'Chinese yuan'),
  dkk('DKK\u00a0', 'Danish krone'),
  idr('Rp', 'Indonesian rupiah'),
  jpy('¥', 'Japanese yen'),
  myr('RM', 'Malaysian ringgit'),
  mxn(r'MX$', 'Mexican peso'),
  npr('NPR\u00a0', 'Nepalese rupee'),
  nzd(r'NZ$', 'New Zealand dollar'),
  ngn('₦', 'Nigerian naira'),
  nok('NOK\u00a0', 'Norwegian krone'),
  pkr('PKR\u00a0', 'Pakistani rupee'),
  php('₱', 'Philippine peso'),
  pln('PLN\u00a0', 'Polish zloty'),
  rub('₽', 'Russian ruble'),
  sar('SAR\u00a0', 'Saudi riyal'),
  sgd(r'S$', 'Singapore dollar'),
  zar('R', 'South African rand'),
  krw('₩', 'South Korean won'),
  lkr('LKR\u00a0', 'Sri Lankan rupee'),
  sek('SEK\u00a0', 'Swedish krona'),
  chf('CHF\u00a0', 'Swiss franc'),
  thb('฿', 'Thai baht'),
  try_('₺', 'Turkish lira', 'TRY'),
  aed('AED\u00a0', 'UAE dirham'),
  vnd('₫', 'Vietnamese dong');

  const Currency(this.symbol, this.label, [this._code]);

  final String symbol;
  final String label;
  final String? _code;

  /// ISO 4217 code, e.g. `"INR"`.
  String get code => _code ?? name.toUpperCase();

  static Currency fromCode(String code) =>
      values.firstWhere((c) => c.code == code, orElse: () => inr);
}
