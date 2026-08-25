// Flutter imports:
import 'package:flutter/widgets.dart';

class BankCompany {
  final String englishName;
  final String persianName;
  final Function(BuildContext context) iconFile;

  BankCompany({
    required this.englishName,
    required this.persianName,
    required this.iconFile,
  });

  // copyWith
  BankCompany copyWith({
    String? englishName,
    String? persianName,
    Function(BuildContext context)? iconFile,
  }) {
    return BankCompany(
      englishName: englishName ?? this.englishName,
      persianName: persianName ?? this.persianName,
      iconFile: iconFile ?? this.iconFile,
    );
  }
}
