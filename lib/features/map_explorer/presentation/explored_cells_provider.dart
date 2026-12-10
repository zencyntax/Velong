import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/sync_service.dart';

final exploredCellsProvider = FutureProvider<Set<String>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) return const {};
  final rows = await client
      .from('explored_cells')
      .select('cell_id')
      .eq('user_id', user.id);
  return {for (final r in rows) r['cell_id'] as String};
});
