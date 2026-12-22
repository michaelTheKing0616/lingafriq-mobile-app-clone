import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/snap_provider.dart';
import 'package:lingafriq/screens/snap/ui/snap_theme.dart';
import 'package:lingafriq/services/connectivity_service.dart';

class SnapStreaksScreen extends ConsumerStatefulWidget {
  const SnapStreaksScreen({super.key});

  @override
  ConsumerState<SnapStreaksScreen> createState() => _SnapStreaksScreenState();
}

class _SnapStreaksScreenState extends ConsumerState<SnapStreaksScreen> {
  bool _loading = true;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _offline = false;
    });
    final online = await ConnectivityService.hasInternet();
    if (!mounted) return;
    if (!online) {
      setState(() {
        _loading = false;
        _offline = true;
      });
      return;
    }
    await ref.read(snapProvider.notifier).loadStreaks();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(snapProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: SnapUi.scaffoldBg(isDark),
      appBar: AppBar(
        backgroundColor: SnapUi.scaffoldBg(isDark),
        title: const Text('Streaks'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SnapUi.cardBg(isDark),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Text('Streak', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Counts come from the server after a verified snap exchange.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_offline)
            _statusCard(
              isDark,
              'You are offline. Streaks need a connection.',
            )
          else if (state.errorMessage != null)
            _statusCard(isDark, state.errorMessage!)
          else if (_namedStreaks(state.streaks).isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SnapUi.cardBg(isDark),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text('No active streaks yet.'),
            )
          else
            ..._namedStreaks(state.streaks).map((item) {
              final String userName = _storedStreakUsername(item);
              final dynamic countRaw = item['streak_count'] ?? item['streakCount'];
              final int? count = countRaw is num
                  ? countRaw.toInt()
                  : int.tryParse('$countRaw');
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SnapUi.cardBg(isDark),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(child: Icon(Icons.person_outline)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (count != null) ...[
                            const SizedBox(height: 2),
                            Text('$count day streak'),
                          ],
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/snap-camera'),
                      style: FilledButton.styleFrom(
                        backgroundColor: SnapUi.accent(),
                      ),
                      child: const Icon(Icons.camera_alt, size: 18),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statusCard(bool isDark, String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SnapUi.cardBg(isDark),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _reload,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

String _storedStreakUsername(Map<String, dynamic> item) {
  final dynamic raw =
      item['peer_username'] ?? item['username'] ?? item['peerUsername'];
  if (raw == null) return '';
  return raw.toString().trim();
}

List<Map<String, dynamic>> _namedStreaks(List<Map<String, dynamic>> streaks) {
  return streaks
      .where((Map<String, dynamic> item) => _storedStreakUsername(item).isNotEmpty)
      .toList();
}
