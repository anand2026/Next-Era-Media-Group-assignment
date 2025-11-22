import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'wallet_service.dart';
import '../../auth/models/user_model.dart';

final walletServiceProvider = Provider<WalletService>((ref) => WalletService());

final creditsStreamProvider = StreamProvider<int>((ref) {
  return ref.watch(walletServiceProvider).getCreditsStream();
});

final userStreamProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(walletServiceProvider).getUserStream();
});
