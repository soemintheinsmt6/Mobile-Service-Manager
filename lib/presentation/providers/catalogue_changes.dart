import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'brand_provider.dart';
import 'fault_provider.dart';
import 'technician_provider.dart';

/// Runs [onChange] whenever a brand, error or technician changes. Loaded
/// services keep their own copies of these, so they have to be read again.
void listenToCatalogue(Ref ref, void Function() onChange) {
  ref.listen(brandsProvider, (_, __) => onChange());
  ref.listen(faultsProvider, (_, __) => onChange());
  ref.listen(techniciansProvider, (_, __) => onChange());
}
