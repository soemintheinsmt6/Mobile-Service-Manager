import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/utils.dart';
import 'form_section.dart';
import 'titled_panel.dart';

class InfoCard extends StatelessWidget {
  const InfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return TitledPanel(
      title: t.about,
      child: Column(
        children: [
          Image.asset('assets/branding.png', width: 80, height: 80),
          const SizedBox(height: 14),
          Text('Mobile Service Manager',
              style: kHeaderTextStyle.copyWith(fontSize: 17)),
          const SizedBox(height: 4),
          const Text('Version 1.0.0 (1)', style: kMutedTextStyle),
          const SizedBox(height: 22),
          FormSection(
            title: t.contactMe,
            rows: [
              _link(
                  'soeminthein.com',
                  // As large as the logos look: their images have a margin.
                  const Padding(
                    padding: EdgeInsets.all(1.75),
                    child: CircleAvatar(
                      radius: 10.25,
                      backgroundColor: AppColors.indigo,
                      child: Icon(CupertinoIcons.globe,
                          size: 14, color: Colors.white),
                    ),
                  ),
                  'https://soeminthein.com/'),
              _link('Facebook', _logo('assets/facebook.png'),
                  'https://www.facebook.com/soemin.thein.mdy'),
              _link('LinkedIn', _logo('assets/linkedin.png'),
                  'https://www.linkedin.com/in/soemin-thein/'),
            ],
          ),
          Text(
            'Copyright © 2025 com.soeminthein.\nAll rights reserved.',
            textAlign: TextAlign.center,
            style: kMutedTextStyle.copyWith(fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _logo(String asset) => Image.asset(asset, width: 24, height: 24);

  Widget _link(String name, Widget logo, String url) => Semantics(
        link: true,
        child: InkWell(
          onTap: () => openUrl(url),
          child: Container(
            height: kTableRowHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 10,
              children: [
                logo,
                Expanded(child: Text(name, style: kDefaultTextStyle)),
                const Icon(CupertinoIcons.arrow_up_right,
                    size: 14, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      );
}
