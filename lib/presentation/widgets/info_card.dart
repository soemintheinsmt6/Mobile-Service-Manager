import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/utils.dart';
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
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/branding.png', width: 96, height: 96),
          ),
          const SizedBox(height: 16),
          const Text('Mobile Service Manager', style: kSectionTextStyle),
          const SizedBox(height: 4),
          const Text('Version 1.0.0 (1)', style: kMutedTextStyle),
          const SizedBox(height: 12),
          const Text('Copyright © 2025 com.soeminthein.\nAll rights reserved.',
              textAlign: TextAlign.center, style: kMutedTextStyle),
          const SizedBox(height: 24),
          Text(t.contactMe, style: kDefaultTextStyle),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              _link('Facebook', 'assets/facebook.png',
                  'https://www.facebook.com/soemin.thein.16696'),
              _link('LinkedIn', 'assets/linkedin.png',
                  'https://www.linkedin.com/in/soemin-thein/'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _link(String name, String asset, String url) => IconButton(
        tooltip: name,
        onPressed: () => openUrl(url),
        icon: Image.asset(asset, width: 40, height: 40),
      );
}
