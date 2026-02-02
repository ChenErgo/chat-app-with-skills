import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

class WsStatusBanner extends ConsumerWidget {
  const WsStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final ws = ref.read(wsServiceProvider);
    return StreamBuilder<bool>(
      stream: ws.connectionStream,
      builder: (context, snapshot) {
        final connected = snapshot.data ?? true;
        if (connected) return const SizedBox.shrink();
        return Container(
          color: Colors.red.shade600,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            strings.t('connecting'),
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}
