import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/constants.dart';

/// A title, a body that scrolls when space is short, and a footer that stays
/// visible. Used for dialogs and the entry form.
class TitledPanel extends StatelessWidget {
  const TitledPanel({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.showClose = true,
  });

  final String title;
  final Widget child;
  final Widget? footer;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // Beside a page, the line below meets the PageHeader's line.
            height: showClose ? 56 : 67,
            padding: const EdgeInsets.only(left: kPagePadding, right: 10),
            child: Row(
              children: [
                Expanded(child: Text(title, style: kSectionTextStyle)),
                if (showClose)
                  IconButton(
                    tooltip: AppLocalizations.of(context)!.close,
                    iconSize: 20,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                  horizontal: kPagePadding, vertical: 12),
              child: child,
            ),
          ),
          if (footer != null) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: kPagePadding, vertical: 12),
              child: footer,
            ),
          ],
        ],
      ),
    );
  }
}
