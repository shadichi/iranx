// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/purchase/invoice_purchase_controller.dart';
import '../common/spin_kit_three_bounce.dart';
import '../textfield/custom_text_field.dart';

class InvoiceDiscountSection extends StatefulWidget {
  final InvoicePurchaseController invoicePurchaseController;

  const InvoiceDiscountSection({
    super.key,
    required this.invoicePurchaseController,
  });

  @override
  State<InvoiceDiscountSection> createState() => _InvoiceDiscountSectionState();
}

class _InvoiceDiscountSectionState extends State<InvoiceDiscountSection> {
  TextEditingController discountCodeController = TextEditingController();

  @override
  void dispose() {
    discountCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        Obx(() {
          bool isLoading =
              widget.invoicePurchaseController.isRefetchingFactor.value ||
              widget.invoicePurchaseController.isDiscountLoading.value;

          return CustomTextField(
            labelText: 'discount_code'.tr,
            parentContext: context,
            controller: discountCodeController,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.text,
            suffixIcon: SizedBox(
              height: 56,
              width: 56,
              child: Center(
                child: InkWell(
                  highlightColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  onTap: isLoading
                      ? null
                      : widget
                            .invoicePurchaseController
                            .isDiscountCodeApplied
                            .value
                      ? () {
                          //empty the code
                          discountCodeController.text = '';
                          //remove the discount logic
                          //calculate price
                          widget.invoicePurchaseController.calculateTotalPrice(
                            discountRemoved: true,
                          );
                        }
                      : () async {
                          //calculate price
                          widget.invoicePurchaseController.calculateTotalPrice(
                            discountApplied: true,
                            discountCode: discountCodeController.text,
                          );
                        },
                  child: isLoading
                      ? SpinKitThreeBounce(
                          color: theme.colorScheme.primary,
                          size: 14,
                        )
                      : Text(
                          widget
                                  .invoicePurchaseController
                                  .isDiscountCodeApplied
                                  .value
                              ? 'remove'.tr
                              : 'apply'.tr,
                          style: theme.textTheme.titleSmall!.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                ),
              ),
            ),
            onSubmitted: isLoading
                ? null
                : (value) async {
                    //calculate price
                    widget.invoicePurchaseController.calculateTotalPrice(
                      discountApplied: true,
                      discountCode: discountCodeController.text,
                    );
                  },
          );
        }),
      ],
    );
  }
}
