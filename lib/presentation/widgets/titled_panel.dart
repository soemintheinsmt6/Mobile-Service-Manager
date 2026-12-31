import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/constants.dart';

/// The content of a dialog: a title, a body that scrolls when space is short,
/// and buttons that stay visible.
class TitledPanel extends StatelessWidget {
  const TitledPanel({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });

  final String title;
  final Widget child;

  /// The main button, shown beside Cancel. Without one, the dialog gets a
  /// close button instead.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.only(left: kPagePadding, right: 10),
            child: Row(
              children: [
                Expanded(child: Text(title, style: kSectionTextStyle)),
                if (action == null)
                  IconButton(
                    tooltip: t.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(CupertinoIcons.xmark, size: 15),
                  ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding:
                  const EdgeInsets.fromLTRB(kPagePadding, 2, kPagePadding, 6),
              child: child,
            ),
          ),
          if (action != null) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(t.cancel),
                  ),
                  action!,
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
