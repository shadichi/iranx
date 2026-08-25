// Dart imports:
import 'dart:io';
import 'dart:ui' as ui;

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// Project imports:
import '../../res/iconsax.dart';
import '../controllers/routes/app_navigator.dart';
import '../res/enum/custom_snackbar_position.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/common/scanner_bold_corners_painter.dart';
import '../widgets/common/snack_bars.dart';
import '/../global_configs.dart';

class QrCodeScannerScreen extends StatefulWidget {
  final String title;

  const QrCodeScannerScreen({super.key, required this.title});

  @override
  State<QrCodeScannerScreen> createState() => _QrCodeScannerScreenState();
}

class _QrCodeScannerScreenState extends State<QrCodeScannerScreen> {
  Barcode? barcode;

  bool isScanned = false;
  bool isLoading = false;
  bool isFlashOn = false;

  MobileScannerController mobileScannerController = MobileScannerController();

  void _handleBarcode(BarcodeCapture barcodes) {
    //use isScanned to check if code scanned don't try scan code again
    if (!isScanned) {
      setState(() {
        isScanned = true;
        barcode = barcodes.barcodes.firstOrNull;
      });
      returnBack();
    }
  }

  void returnBack() {
    AppNavigator.pop(result: barcode?.displayValue);
  }

  Future<void> _pickImageWithFilePicker() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result == null || result.files.isEmpty) return; // cancelled

    final path = result.files.single.path;

    if (path == null) {
      _showErrorSnackBar();
      return;
    }

    customLogger.error(
      'QR gallery path=$path exists=${File(path).existsSync()}',
    );

    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final preparedPath = await prepareImageForQrScan(path);

      final capture = await mobileScannerController.analyzeImage(
        preparedPath,
        formats: const [BarcodeFormat.qrCode],
      );

      final scannedCode =
          capture?.barcodes.firstOrNull?.displayValue ??
          capture?.barcodes.firstOrNull?.rawValue;

      if (scannedCode != null && scannedCode.isNotEmpty) {
        if (!mounted) return;
        AppNavigator.pop(result: scannedCode);
        return;
      }

      _showErrorSnackBar();
    } catch (error, stackTrace) {
      customLogger.error('Gallery QR scan failed: $error\n$stackTrace');
      _showErrorSnackBar();
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<String> prepareImageForQrScan(String sourcePath) async {
    final bytes = await File(sourcePath).readAsBytes();

    // First decode (Flutter applies EXIF orientation here)
    final baseCodec = await ui.instantiateImageCodec(bytes);
    final baseFrame = await baseCodec.getNextFrame();
    final base = baseFrame.image;

    const maxSide = 1280;
    final needsResize = base.width > maxSide || base.height > maxSide;

    late ui.Image image;
    if (needsResize) {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: base.width >= base.height ? maxSide : null,
        targetHeight: base.height > base.width ? maxSide : null,
      );
      image = (await codec.getNextFrame()).image;
      base.dispose();
    } else {
      image = base;
    }

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw StateError('Failed to encode image for QR analysis');
    }

    final out = File(
      '${Directory.systemTemp.path}/qr_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await out.writeAsBytes(byteData.buffer.asUint8List());
    return out.path;
  }

  void _showErrorSnackBar() {
    showSnackBar(
      title: 'error'.tr,
      message: 'barcode_not_found'.tr,
      type: SnackBarType.fail,
    );
  }

  @override
  void initState() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      setState(() {
        isScanned = false;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    mobileScannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return CustomScaffold(
      appBarText: widget.title,
      appBarBottomLoading: isLoading,
      bodyBuilder: (context) => Stack(
        children: [
          MobileScanner(
            onDetect: _handleBarcode,
            controller: mobileScannerController,
          ),
          Positioned(
            top: 102,
            right: 57,
            left: 57,
            child: CustomPaint(
              size: const Size(250, 250),
              painter: ScannerBoldCornersPainter(),
            ),
          ),
          if (barcode != null)
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => returnBack(),
                    child: Container(
                      padding: globalMarginAll,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onPrimary,
                        borderRadius: globalBorderRadius,
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 8),
                          Text(
                            barcode?.displayValue ?? "",
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            size: 18,
                            Iconsax.scan_barcode_linear,
                            color: theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Positioned(
            bottom: 32,
            left: 32,
            right: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    mobileScannerController.toggleTorch();

                    setState(() {
                      isFlashOn = !isFlashOn;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.outline,
                    ),
                    child: Padding(
                      padding: globalMarginAll * 2,
                      child: Icon(
                        size: 24,
                        isFlashOn
                            ? Iconsax.flash_slash_linear
                            : Iconsax.flash_1_linear,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await _pickImageWithFilePicker();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.outline,
                    ),
                    child: Padding(
                      padding: globalMarginAll * 2,
                      child: Icon(
                        size: 24,
                        Iconsax.gallery_linear,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
