import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/presentation/widgets/relief/relief_prompt_sheet.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Bottom navigation shared by the home, action, and calendar tabs.
class AppShell extends HookConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool onHomeList = GoRouterState.of(context).uri.path == '/home';
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    final String promptKey = snapshot.maybeWhen(
      data: (HomeSnapshot data) => data.prompts
          .map(
            (ReliefPrompt prompt) =>
                '${prompt.sectionId}:${prompt.lowestStageReliefCount}',
          )
          .join(','),
      orElse: () => '',
    );
    final ObjectRef<Set<String>> shown = useRef<Set<String>>(<String>{});
    useEffect(() {
      if (promptKey.isEmpty) {
        return null;
      }
      var alive = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!alive || !context.mounted) {
          return;
        }
        final HomeSnapshot? data = snapshot.asData?.value;
        if (data == null) {
          return;
        }
        final List<ReliefPrompt> pending = <ReliefPrompt>[];
        for (final ReliefPrompt prompt in data.prompts) {
          final String key =
              '${prompt.sectionId}:${prompt.lowestStageReliefCount}';
          if (shown.value.add(key)) {
            pending.add(prompt);
          }
        }
        if (pending.isEmpty || !context.mounted) {
          return;
        }
        // 同じ読み込みで提案が重なっても、出すのは1回だけにする。
        final ReliefPrompt prompt = pending.first;
        final ReliefPromptChoice? choice = await showReliefPromptSheet(
          context: context,
          prompt: prompt,
        );
        if (choice == null || !context.mounted) {
          return;
        }
        GoRouter.of(context).push(
          '/action/edit/${prompt.mainTargetId}/${prompt.actionId}',
          extra: choice.draft,
        );
      });
      return () {
        alive = false;
      };
    }, <Object?>[promptKey]);

    return Scaffold(
      body: navigationShell,
      floatingActionButton: onHomeList
          ? FloatingActionButton(
              key: const ValueKey<String>('home-add-goal'),
              tooltip: l10n.setupAddMainTarget,
              onPressed: () => context.push('/setup'),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          ref.read(actionFocusRequestProvider.notifier).clear();
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.play_circle_outline),
            selectedIcon: const Icon(Icons.play_circle),
            label: l10n.navAction,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navCalendar,
          ),
        ],
      ),
    );
  }
}
