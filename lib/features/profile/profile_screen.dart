import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/ambient_background.dart';
import '../../data/models/device_info.dart';
import '../../services/performance_config.dart';

/// Profile gaya iOS Settings inset grouped + kartu Apple ID.
///
/// - Tidak ada kotak border kaku; grup radius 22 fill #15151C.
/// - Baris: ikon rounded-square berwarna 32x32 + label putih 15 + nilai
///   kanan #8E8E93 14; divider tipis indent 56 antar baris (bukan yang terakhir).
/// - Storage diformat MB/GB dari nilai MB (bug satuan Fase 9.5 diperbaiki).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static String _formatStorageMb(int mb) {
    if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(1)} GB';
    return '$mb MB';
  }

  static List<Widget> _deviceRows(AsyncValue<DeviceInfo> info) {
    return info.when(
      data: (d) => <Widget>[
        _SettingsRow(
          CupertinoIcons.phone,
          AppTheme.accentPurple,
          'Model',
          '${d.model} (${d.manufacturer})',
        ),
        _SettingsRow(
          CupertinoIcons.desktopcomputer,
          AppTheme.accent2,
          'Versi Android',
          '${d.androidVersion} (SDK ${d.sdkInt})',
        ),
        _SettingsRow(
          CupertinoIcons.speedometer,
          const Color(0xFF34C759),
          'RAM',
          '${d.ramMb} MB',
        ),
        _SettingsRow(
          CupertinoIcons.folder,
          const Color(0xFF0A84FF),
          'Penyimpanan',
          '${_formatStorageMb(d.storageFreeMb)} bebas / '
              '${_formatStorageMb(d.storageTotalMb)} total',
        ),
      ],
      loading: () => <Widget>[
        const _SettingsRow(
          CupertinoIcons.phone,
          AppTheme.accentPurple,
          'Memuat perangkat...',
          'Tunggu sebentar',
        ),
      ],
      error: (_, __) => <Widget>[
        const _SettingsRow(
          CupertinoIcons.info_circle,
          AppTheme.textMuted,
          'Info',
          'Tidak dapat diambil',
        ),
      ],
    );
  }

  static List<Widget> _appRows(AsyncValue<PerformanceConfig> config) {
    final mode = (config.value?.isLowEnd ?? false) ? 'Lite' : 'Standard';
    return <Widget>[
      const _SettingsRow(
        CupertinoIcons.info_circle,
        AppTheme.accentPurple,
        'Nama',
        'Jaylircy',
      ),
      const _SettingsRow(
        CupertinoIcons.info_circle,
        AppTheme.accent2,
        'Versi',
        AppConstants.APP_VERSION,
      ),
      _SettingsRow(
        CupertinoIcons.speedometer,
        const Color(0xFF34C759),
        'Mode performa',
        mode,
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(deviceInfoProvider);
    final config = ref.watch(performanceConfigProvider);
    final mode = (config.value?.isLowEnd ?? false) ? 'Lite' : 'Standard';
    final android = info.value?.androidVersion ?? '—';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AmbientBackground(),
          CustomScrollView(
            slivers: <Widget>[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Profil', style: AppTheme.largeTitle),
                      SizedBox(height: 4),
                      Text(
                        'Akun & informasi perangkat',
                        style: AppTheme.subtitle,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _ProfileHeader(mode: mode, android: android),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == 0) {
                        return _InsetGroup(
                          title: 'Perangkat',
                          icon: CupertinoIcons.phone,
                          iconColor: AppTheme.accentPurple,
                          children: _deviceRows(info),
                        );
                      }
                      if (index == 1) {
                        return _InsetGroup(
                          title: 'Aplikasi',
                          icon: CupertinoIcons.info_circle,
                          iconColor: AppTheme.accent2,
                          children: _appRows(config),
                        );
                      }
                      return const _NoLoginNote();
                    },
                    childCount: 3,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.mode, required this.android});

  final String mode;
  final String android;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.groupDecoration,
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[AppTheme.accentPurple, AppTheme.accent2],
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              'J',
              style: TextStyle(
                color: AppTheme.textOnDark,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'Pengguna Perangkat',
                  style: TextStyle(
                    color: AppTheme.textOnDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Jaylircy · v${AppConstants.APP_VERSION} · Mode $mode · Android $android',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsetGroup extends StatelessWidget {
  const _InsetGroup({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.insetGroup,
        borderRadius: BorderRadius.circular(AppTheme.groupRadius),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Row(
              children: <Widget>[
                _IconBadge(iconColor, icon),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textOnDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          for (int index = 0; index < children.length; index++) ...<Widget>[
            if (index > 0) const _InsetDivider(),
            children[index],
          ],
        ],
      ),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  const _InsetDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 56),
      child: Divider(height: 1, color: AppTheme.divider),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge(this.color, this.icon);

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withAlpha(0x33),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(
    this.icon,
    this.color,
    this.label,
    this.value,
  );

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: <Widget>[
          _IconBadge(color, icon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textOnDark,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF8E8E93),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoLoginNote extends StatelessWidget {
  const _NoLoginNote();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 8),
      child: Text(
        'Tanpa login — data tersimpan di perangkat.',
        style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
      ),
    );
  }
}