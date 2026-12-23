import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/device_info.dart';
import '../../services/performance_config.dart';

/// Profile screen (Fase 8 → Fase 9).
///
/// Digunakan untuk informasi perangkat & aplikasi. Tombol debug audio
/// sementara dari Fase 8 telah dihapus di Fase 9.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncInfo = ref.watch(deviceInfoProvider);
    final asyncConfig = ref.watch(performanceConfigProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile',
                      style: TextStyle(
                          color: AppTheme.textOnDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 24)),
                  SizedBox(height: 2),
                  Text('Akun & informasi perangkat',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == 0) {
                    return _DeviceInfoCard(info: asyncInfo);
                  }
                  if (index == 1) {
                    return _AppCard(config: asyncConfig);
                  }
                  return _NoLoginCard();
                },
                childCount: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu info perangkat (RAM, storage, model, Android version).
class _DeviceInfoCard extends ConsumerWidget {
  const _DeviceInfoCard({required this.info});

  final AsyncValue<DeviceInfo> info;

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return info.when(
      data: (device) => _build(device),
      loading: () => _buildSkeleton(),
      error: (_, __) => _buildError(),
    );
  }

  Widget _buildSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: const ListTile(
        contentPadding: EdgeInsets.all(14),
        title: Text(
          'Memuat perangkat...',
          style: TextStyle(color: AppTheme.textOnDark),
        ),
        subtitle: Text(
          'Tunggu sebentar',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Perangkat',
              style: TextStyle(
                color: AppTheme.textOnDark,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          _row(CupertinoIcons.info_circle, 'Info', 'Tidak dapat diambil'),
        ],
      ),
    );
  }

  Widget _build(DeviceInfo d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Perangkat',
                style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
          _row(CupertinoIcons.phone, 'Model', '${d.model} (${d.manufacturer})'),
          _row(CupertinoIcons.desktopcomputer, 'Versi Android',
              '${d.androidVersion} (SDK ${d.sdkInt})'),
          _row(CupertinoIcons.info_circle, 'RAM', '${d.ramMb} MB'),
          _row(CupertinoIcons.folder, 'Penyimpanan',
              '${_formatBytes(d.storageFreeMb)} bebas / ${_formatBytes(d.storageTotalMb)} total'),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppTheme.textOnDark, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu info aplikasi (versi & mode performa).
class _AppCard extends ConsumerWidget {
  const _AppCard({required this.config});

  final AsyncValue<PerformanceConfig> config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return config.when(
      data: (c) => _build(c),
      loading: () => _buildSkeleton(),
      error: (_, __) => _build(const PerformanceConfig()),
    );
  }

  Widget _buildSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: const ListTile(
        contentPadding: EdgeInsets.all(14),
        title: Text('Memuat aplikasi...',
            style: TextStyle(color: AppTheme.textOnDark)),
      ),
    );
  }

  Widget _build(PerformanceConfig c) {
    final mode = c.isLowEnd ? 'Lite' : 'Standard';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text('Aplikasi',
                style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
          _row(CupertinoIcons.info_circle, 'Nama', 'Jaylircy'),
          _row(CupertinoIcons.info_circle, 'Versi', AppConstants.APP_VERSION),
          _row(CupertinoIcons.speedometer, 'Mode performa', mode),
          _row(CupertinoIcons.info_circle, 'Catatan',
              'Tanpa login — data tersimpan di perangkat.'),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppTheme.textOnDark, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu info tambahan.
class _NoLoginCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.cardDecoration,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child:
              const Icon(CupertinoIcons.lock_shield, color: AppTheme.textMuted),
        ),
        title: const Text('Tanpa login',
            style: TextStyle(
                color: AppTheme.textOnDark, fontWeight: FontWeight.w600)),
        subtitle: const Text('Data tetap disimpan di perangkat',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ),
    );
  }
}
