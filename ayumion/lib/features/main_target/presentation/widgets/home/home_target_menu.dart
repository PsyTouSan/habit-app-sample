import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

enum _TargetMenuAction { edit, delete }

/// カード末尾のメニュー。詳細を開くタップとは分ける。
class HomeTargetMenu extends StatelessWidget {
  const HomeTargetMenu({required this.target, super.key});

  final MainTarget target;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<_TargetMenuAction>(
      key: ValueKey<String>('home-target-menu-${target.id}'),
      tooltip: l10n.homeTargetMenu(target.vision),
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) {
        switch (action) {
          case _TargetMenuAction.edit:
            context.push('/setup/${target.id}');
          case _TargetMenuAction.delete:
            showDialog<void>(
              context: context,
              builder: (BuildContext context) =>
                  _DeleteTargetDialog(target: target),
            );
        }
      },
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<_TargetMenuAction>>[
          PopupMenuItem<_TargetMenuAction>(
            key: const ValueKey<String>('home-target-edit'),
            value: _TargetMenuAction.edit,
            child: Text(l10n.homeEditTarget),
          ),
          PopupMenuItem<_TargetMenuAction>(
            key: const ValueKey<String>('home-target-delete'),
            value: _TargetMenuAction.delete,
            child: Text(l10n.homeDeleteTarget),
          ),
        ];
      },
    );
  }
}

class _DeleteTargetDialog extends HookConsumerWidget {
  const _DeleteTargetDialog({required this.target});

  final MainTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ValueNotifier<bool> busy = useState(false);
    final ValueNotifier<bool> failed = useState(false);

    Future<void> remove() async {
      if (busy.value) {
        return;
      }
      busy.value = true;
      failed.value = false;
      try {
        await ref.read(deleteMainTargetProvider).execute(target.id);
        if (!context.mounted) {
          return;
        }
        ref.invalidate(homeSnapshotProvider);
        Navigator.of(context).pop();
      } catch (_) {
        if (context.mounted) {
          failed.value = true;
          busy.value = false;
        }
      }
    }

    return AlertDialog(
      key: const ValueKey<String>('home-delete-dialog'),
      title: Text(l10n.homeDeleteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.homeDeleteBody(target.vision)),
          if (failed.value) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.homeDeleteFailed,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: busy.value ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.homeCancel),
        ),
        TextButton(
          key: const ValueKey<String>('home-delete-confirm'),
          onPressed: busy.value ? null : remove,
          child: Text(l10n.homeDeleteConfirm),
        ),
      ],
    );
  }
}
