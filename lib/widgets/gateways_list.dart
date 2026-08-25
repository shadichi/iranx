// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../controllers/utils/size_controller.dart';
import '/../controllers/gateway_controller.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import 'common/custom_cached_network_image.dart';
import 'common/mini_custom_error_widget.dart';
import 'shimmer/bank_card_shimmer.dart';
import 'shimmer/base/custom_list_shimmer.dart';

class GatewaysList extends StatefulWidget {
  final GatewayController gatewayController;
  final Function()? onItemClicked;
  final EdgeInsets padding;

  //you can bath either one of the two or none at all
  final String? type;
  final String? moduleSlug;

  final String text;

  final bool needToExcludeWallet;
  final Function(bool)? gatewayLoadCompleted;

  const GatewaysList({
    super.key,
    required this.gatewayController,
    required this.text,
    this.onItemClicked,
    this.padding = EdgeInsets.zero,
    this.type,
    this.moduleSlug,
    this.needToExcludeWallet = true,
    this.gatewayLoadCompleted,
  });

  @override
  State<GatewaysList> createState() => _GatewaysListState();
}

class _GatewaysListState extends State<GatewaysList> {
  bool isLoading = false;
  bool errorWhileFetching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.gatewayController.gateways.isEmpty) {
        await getGateways();
      }
    });
  }

  Future<void> getGateways() async {
    setState(() {
      isLoading = true;
      errorWhileFetching = false;
    });
    bool result = await widget.gatewayController.getGateways(
      type: widget.type,
      moduleSlug: widget.moduleSlug,
    );

    //set error when gateways are null
    errorWhileFetching = widget.gatewayController.gateways.isEmpty || !result;

    if (widget.needToExcludeWallet) {
      widget.gatewayController.gateways.removeWhere(
        (element) => element.slug == WalletController.walletSlug,
      );
    }

    setState(() {
      isLoading = false;
    });

    if (widget.gatewayLoadCompleted != null) {
      //return true if there is no error and fetched successfully
      widget.gatewayLoadCompleted!(!errorWhileFetching);
    }
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.padding,
          child: Text(
            widget.text,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(height: 12),
        isLoading
            ? Padding(
                padding: widget.padding,
                child: SizedBox(
                  height: 48,
                  width: width,
                  child: CustomListShimmer(
                    listItem: const BanksCardsShimmer(),
                    itemCount: 2,
                    scrollDirection: Axis.horizontal,
                    separator: const SizedBox(width: 8),
                  ),
                ),
              )
            : errorWhileFetching
            ? MiniCustomErrorWidget(onRetry: () async => await getGateways())
            : GetBuilder<GatewayController>(
                init: widget.gatewayController,
                builder: (context) {
                  return SizedBox(
                    height: 48,
                    width: width,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.gatewayController.gateways.length,
                      shrinkWrap: true,
                      padding: widget.padding,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        return Obx(
                          () => FilterChip(
                            padding: EdgeInsets.zero,
                            label: Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CustomCachedNetworkImage(
                                    imageUrl: widget
                                        .gatewayController
                                        .gateways[index]
                                        .imageUrl,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.gatewayController.gateways[index].name,
                                ),
                              ],
                            ),
                            labelPadding: const EdgeInsets.fromLTRB(
                              16,
                              8,
                              16,
                              8,
                            ),
                            selected:
                                widget
                                    .gatewayController
                                    .selectedGatewayIndex
                                    .value ==
                                index,
                            showCheckmark: false,
                            side: BorderSide(
                              color:
                                  widget
                                          .gatewayController
                                          .selectedGatewayIndex
                                          .value ==
                                      index
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant,
                            ),
                            onSelected: (selected) {
                              widget
                                      .gatewayController
                                      .selectedGatewayIndex
                                      .value =
                                  index;

                              if (widget.onItemClicked != null) {
                                widget.onItemClicked!();
                              }
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ],
    );
  }
}
