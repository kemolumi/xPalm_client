import 'package:material_ui/material_ui.dart';

class SettingsTile {
  const SettingsTile({
    required this.icon,
    required this.iconShape,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
  });

  final IconData icon;
  final ShapeBorder iconShape;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.title,
    required this.tiles,
    this.outerRadius = 12,
    this.gap = 4,
  });

  final String title;
  final List<SettingsTile> tiles;
  final double outerRadius;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverList(
      delegate: SliverChildListDelegate(
        [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          for (var i = 0; i < tiles.length; i++)
            _SettingsCard(
              tile: tiles[i],
              isFirst: i == 0,
              isLast: i == tiles.length - 1,
              outerRadius: outerRadius,
              gap: gap,
            ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.tile,
    required this.isFirst,
    required this.isLast,
    required this.outerRadius,
    required this.gap,
  });

  final SettingsTile tile;
  final bool isFirst;
  final bool isLast;
  final double outerRadius;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final top = Radius.circular(isFirst ? outerRadius : 0);
    final bottom = Radius.circular(isLast ? outerRadius : 0);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: top,
        topRight: top,
        bottomLeft: bottom,
        bottomRight: bottom,
      ),
    );

    return Card(
      shape: shape,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.only(bottom: isLast ? 0 : gap),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            visualDensity: const VisualDensity(vertical: 2),
            onTap: tile.onTap,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: ShapeDecoration(
                color: colors.secondary,
                shape: tile.iconShape,
              ),
              child: Icon(tile.icon, color: colors.onSecondary),
            ),
            title: Text(tile.title),
            subtitle: tile.subtitle != null ? Text(tile.subtitle!) : null,
            trailing: tile.trailing,
          ),
          Container(
            padding: tile.below != null
                ? const EdgeInsets.only(left: 12, right: 12, bottom: 12)
                : EdgeInsets.zero,
            child: tile.below,
          )
        ],
      ),
    );
  }
}
