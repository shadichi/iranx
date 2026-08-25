// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../res/iconsax.dart';

class SearchInputCustomTextField extends StatefulWidget {
  final TextEditingController searchTextEditingController;
  final FocusNode searchFocus;
  final Function(String) search;

  const SearchInputCustomTextField({
    super.key,
    required this.searchTextEditingController,
    required this.searchFocus,
    required this.search,
  });

  @override
  State<SearchInputCustomTextField> createState() =>
      _SearchInputCustomTextFieldState();
}

class _SearchInputCustomTextFieldState
    extends State<SearchInputCustomTextField> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return TextField(
      focusNode: widget.searchFocus,
      controller: widget.searchTextEditingController,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        contentPadding: globalMargin * 3,
        prefixIcon: Icon(
          size: 24,
          Iconsax.search_normal_1_linear,
          color: theme.colorScheme.outlineVariant,
        ),
        suffixIcon: widget.searchTextEditingController.text.isNotEmpty
            ? InkWell(
                borderRadius: globalBorderRadius * 20,
                onTap: () {
                  widget.searchTextEditingController.text = '';
                  // Reset the filter list to default value
                  widget.search('');
                },
                child: const Icon(size: 16, Icons.close_rounded),
              )
            : null,
        focusedBorder: InputBorder.none,
      ),
      textAlignVertical: TextAlignVertical.center,
      onChanged: (value) {
        setState(() {
          widget.searchTextEditingController.text = value;
        });
        widget.search(value);
      },
    );
  }
}
