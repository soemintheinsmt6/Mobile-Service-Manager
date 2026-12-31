import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import 'icon_tile.dart';

typedef SidebarItem = ({IconData icon, Color color, String label});
typedef SidebarGroup = ({String title, List<SidebarItem> items});

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.groups,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<SidebarGroup> groups;

  /// Counted across all groups.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    var index = 0;

    return Container(
      width: kSidebarWidth,
      decoration: const BoxDecoration(
        color: AppColors.sidebar,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            10,
            // MainFlutterWindow.swift puts the window buttons here.
            defaultTargetPlatform == TargetPlatform.macOS ? 34 : 8,
            10,
            10,
          ),
          children: [
            for (final group in groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                child: Text(group.title, style: kCaptionTextStyle),
              ),
              for (final item in group.items) _item(item, index++),
            ],
          ],
        ),
      ),
    );
  }

  Widget _item(SidebarItem item, int index) {
    final isSelected = index == selectedIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected ? AppColors.sidebarSelected : Colors.transparent,
          borderRadius: BorderRadius.circular(kRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(kRadius),
            hoverColor: AppColors.border,
            onTap: () => onSelected(index),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                spacing: 9,
                children: [
                  IconTile(icon: item.icon, color: item.color),
                  Expanded(
                    child: Text(
                      item.label,
                      style: kDefaultTextStyle.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : null),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
