// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '/../models/bank/bank_company.dart';
import '/../res/assets.dart';
import 'key/all_controllers_key.dart';

List<BankCompany> allBanks = [
  BankCompany(
    englishName: "Ayandeh",
    persianName: "آینده",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Ayandeh_svg;
    },
  ),
  BankCompany(
    englishName: "BankCompany Markazi",
    persianName: "بانک مرکزی",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Bank_Markazi_svg;
    },
  ),
  BankCompany(
    englishName: "BankCompanyino",
    persianName: "بانکینو",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Bankino_svg;
    },
  ),
  BankCompany(
    englishName: "Blu BankCompany",
    persianName: "بلو بانک",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Blu_Bank_svg;
    },
  ),
  BankCompany(
    englishName: "Caspian",
    persianName: "کاسپین",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Caspian_svg;
    },
  ),
  BankCompany(
    englishName: "Dey",
    persianName: "دی",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Dey_svg;
    },
  ),
  BankCompany(
    englishName: "Eghtesad Novin",
    persianName: "اقتصاد نوین",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Eghtesad_Novin_svg;
    },
  ),
  BankCompany(
    englishName: "FutureBankCompany",
    persianName: "فیوچر بانک",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Futurebank_svg;
    },
  ),
  BankCompany(
    englishName: "Gardeshgari",
    persianName: "گردشگری",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Gardeshgari_svg;
    },
  ),
  BankCompany(
    englishName: "Iran Europe",
    persianName: "ایران اروپا",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Iran_Europe_svg;
    },
  ),
  BankCompany(
    englishName: "Iran Venezuela",
    persianName: "ایران ونزوئلا",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Iran_Venezuela_svg;
    },
  ),
  BankCompany(
    englishName: "Iran Zamin",
    persianName: "ایران زمین",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Iran_Zamin_svg;
    },
  ),
  BankCompany(
    englishName: "Karafarin",
    persianName: "کارآفرین",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Karafarin_svg;
    },
  ),
  BankCompany(
    englishName: "Keshavarzi",
    persianName: "کشاورزی",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Keshavarzi_svg;
    },
  ),
  BankCompany(
    englishName: "Khavar Mianeh",
    persianName: "خاورمیانه",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Khavar_Mianeh_svg;
    },
  ),
  BankCompany(
    englishName: "Maskan",
    persianName: "مسکن",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Maskan_svg;
    },
  ),
  BankCompany(
    englishName: "Mehr Iran",
    persianName: "مهر ایران",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Mehr_Iran_svg;
    },
  ),
  BankCompany(
    englishName: "Melall",
    persianName: "ملل",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Melall_svg;
    },
  ),
  BankCompany(
    englishName: "Mellat",
    persianName: "ملت",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Mellat_svg;
    },
  ),
  BankCompany(
    englishName: "Melli",
    persianName: "ملی",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Melli_svg;
    },
  ),
  BankCompany(
    englishName: "Noor",
    persianName: "نور",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Noor_svg;
    },
  ),
  BankCompany(
    englishName: "Parsian",
    persianName: "پارسیان",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Parsian_svg;
    },
  ),
  BankCompany(
    englishName: "Pasargad",
    persianName: "پاسارگاد",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Pasargad_svg;
    },
  ),
  BankCompany(
    englishName: "Post",
    persianName: "پست بانک",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Post_svg;
    },
  ),
  BankCompany(
    englishName: "Refah",
    persianName: "رفاه",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Refah_svg;
    },
  ),
  BankCompany(
    englishName: "Resalat",
    persianName: "رسالت",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Resalat_svg;
    },
  ),
  BankCompany(
    englishName: "Saderat",
    persianName: "صادرات",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Saderat_svg;
    },
  ),
  BankCompany(
    englishName: "Saman",
    persianName: "سامان",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Saman_svg;
    },
  ),
  BankCompany(
    englishName: "Sanat Madan",
    persianName: "صنعت و معدن",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Sanat_Madan_svg;
    },
  ),
  BankCompany(
    englishName: "Sarmayeh",
    persianName: "سرمایه",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Sarmayeh_svg;
    },
  ),
  BankCompany(
    englishName: "Sepah",
    persianName: "سپه",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Sepah_svg;
    },
  ),
  BankCompany(
    englishName: "Shahr",
    persianName: "شهر",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Shahr_svg;
    },
  ),
  BankCompany(
    englishName: "Sina",
    persianName: "سینا",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Sina_svg;
    },
  ),
  BankCompany(
    englishName: "Standard Chartered",
    persianName: "استاندارد چارترد",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Standard_Chartered_svg;
    },
  ),
  BankCompany(
    englishName: "Taavon Eslami",
    persianName: "تعاون اسلامی",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Taavon_Eslami_svg;
    },
  ),
  BankCompany(
    englishName: "Tejarat",
    persianName: "تجارت",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Tejarat_svg;
    },
  ),
  BankCompany(
    englishName: "Tosee Saderat",
    persianName: "توسعه صادرات",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Tosee_Saderat_svg;
    },
  ),
  BankCompany(
    englishName: "Tosee Taavon",
    persianName: "توسعه تعاون",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Tosee_Taavon_svg;
    },
  ),
  BankCompany(
    englishName: "Tosee",
    persianName: "توسعه",
    iconFile: (context) {
      return Assets.of(context).images.svgs.banks.Tosee_svg;
    },
  ),
];

BankCompany? getBankCompany(String bankName) {
  final bank = allBanks.firstWhereOrNull(
    (item) => bankName.contains(item.persianName),
  );

  if (bank == null) return null;

  final assetsController = Get.find<AssetsController>(
    tag: AllControllersKey.assetsControllerKey,
  );

  return bank.copyWith(
    iconFile: (context) => assetsController.getAsset(bank.iconFile(context)),
  );
}
