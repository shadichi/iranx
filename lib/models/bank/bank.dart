class Bank {
  final String code;
  final String nameEn;
  final String nameFa;

  Bank({required this.code, required this.nameEn, required this.nameFa});
}

Bank defaultBank = Bank(code: '', nameEn: '', nameFa: '');
