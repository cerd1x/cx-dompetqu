import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dompetqu/features/contacts/core/usecase/contacts_use_case.dart';
import 'package:dompetqu/features/dashboard/view/stores/home_source_provider.dart';

/// Batas komposisi: meng-inject [HomeSource] ke [ContactsUseCase].
final contactsUseCaseProvider = Provider<ContactsUseCase>((ref) {
  return ContactsUseCase(ref.watch(homeSourceProvider));
});
