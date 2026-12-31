import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:mobile_service_manager/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/brand.dart';
import '../providers/brand_provider.dart';
import '../widgets/catalog_view.dart';

class BrandListScreen extends ConsumerWidget {
  const BrandListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final notifier = ref.read(brandsProvider.notifier);

    return CatalogView<Brand>(
      title: t.brand,
      addLabel: t.addBrand,
      icon: CupertinoIcons.tag_fill,
      items: ref.watch(brandsProvider),
      onAdd: (name) => notifier.addBrand(Brand(name: name)),
      onRename: (brand, name) => notifier.updateBrand(brand..name = name),
      onDelete: (brand) => notifier.deleteBrand(brand.id),
    );
  }
}
