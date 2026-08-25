// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_slider.dart';

// Project imports:
import '../../../controllers/home/dashboard_controller.dart';
import '/../global_configs.dart';
import '/../res/common/color_scheme.dart';

class HomeSliderSection extends StatefulWidget {
  final List<Widget> slides;
  final CarouselOptions? options;

  const HomeSliderSection({super.key, required this.slides, this.options});

  @override
  State<HomeSliderSection> createState() => _HomeSliderSectionState();
}

class _HomeSliderSectionState extends State<HomeSliderSection> {
  int currentIndex = 0;
  double _maxHeight = 0;

  List<GlobalKey> itemKeys = [];

  CarouselSliderController carouselController = CarouselSliderController();

  @override
  void initState() {
    super.initState();
    itemKeys.addAll(List.generate(widget.slides.length, (_) => GlobalKey()));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 50), _calculateMaxHeight);
    });
  }

  void _calculateMaxHeight() {
    double maxHeight = 0;
    for (var key in itemKeys) {
      final context = key.currentContext;
      if (context != null) {
        final renderBox = context.findRenderObject() as RenderBox;
        final height = renderBox.size.height;
        if (height > maxHeight) maxHeight = height;
      }
    }
    setState(() {
      _maxHeight = maxHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Hidden widgets to measure
        if (_maxHeight == 0) ...[
          const SizedBox(
            height: DashboardController.fixedDashBoardSliderHeight,
          ),
          ...List.generate(widget.slides.length, (index) {
            return Offstage(
              child: Container(
                key: itemKeys[index],
                child: widget.slides[index],
              ),
            );
          }),
        ],

        if (_maxHeight > 0) ...[
          CarouselSlider.builder(
            carouselController: carouselController,
            itemCount: widget.slides.length,
            options:
                (widget.options ??
                        CarouselOptions(
                          height: _maxHeight,
                          aspectRatio: 15 / 7,
                          viewportFraction: 1,
                          enableInfiniteScroll: true,
                          reverse: false,
                          autoPlay: widget.slides.length > 1,
                          autoPlayInterval: const Duration(seconds: 5),
                          autoPlayAnimationDuration: const Duration(
                            milliseconds: 800,
                          ),
                          autoPlayCurve: Curves.fastOutSlowIn,
                          disableCenter: false,
                          scrollDirection: Axis.horizontal,
                        ))
                    .copyWith(
                      scrollPhysics: widget.slides.length == 1
                          ? const NeverScrollableScrollPhysics()
                          : const BouncingScrollPhysics(),
                      onPageChanged: (index, reason) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                    ),
            itemBuilder: (context, index, realIdx) {
              return widget.slides[index];
            },
          ),

          // slider indicator
          if (widget.slides.length > 1)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < widget.slides.length; i++)
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              carouselController.animateToPage(i).then((value) {
                                setState(() {
                                  currentIndex = i;
                                });
                              });
                            },
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: currentIndex == i
                                    ? lightColorScheme.outlineVariant
                                    : lightColorScheme.outline.withValues(
                                        alpha: 0.8,
                                      ),
                                borderRadius: globalBorderRadius,
                              ),
                            ),
                          ),
                          if (i != widget.slides.length - 1)
                            const SizedBox(width: 4),
                        ],
                      ),
                  ],
                ),
              ],
            ),
        ],
      ],
    );
  }
}
