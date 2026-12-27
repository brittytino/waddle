import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/companion.dart';
import '../core/game.dart';
import '../core/plan.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';
import '../widgets/penguin.dart';

final gameProvider = Provider<Game>((ref) => Game.of(ref.watch(daysProvider).value ?? const [], ref.watch(sessionsProvider).value ?? const []));

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final streak = streakOf(ref.watch(daysProvider).value ?? const []);
    final scheme = Theme.of(context).colorScheme;
    final badges = [...game.badges.where((b) => b.done >= b.goal), ...game.badges.where((b) => b.done < b.goal)];
    final won = game.badges.where((b) => b.done >= b.goal).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Level and badges')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Panel(
            color: AppColors.yellow,
            child: Column(children: [
              const Penguin(Mood.happy, size: 130),
              const SizedBox(height: 10),
              Text('Level ${game.level}: ${game.title}', textAlign: TextAlign.center, style: display(28, color: AppColors.ink)),
              const SizedBox(height: 12),
              LevelBar(game, track: const Color(0xFFE0B62A)),
              const SizedBox(height: 8),
              Text('${game.points} points. Next level at ${Game.pointsFor(game.level + 1)}.', textAlign: TextAlign.center, style: body(16, color: AppColors.ink, weight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 16),
          Quests(game),
          const SizedBox(height: 16),
          Tile(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${streak.days} days in a row, ${streak.shields} ${streak.shields == 1 ? 'shield' : 'shields'}', style: display(20)),
              const SizedBox(height: 6),
              Text('Every seventh day earns a shield, three at most. A missed day uses one up, so a single bad day does not take you back to zero.', style: body(15, color: scheme.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(height: 22),
          Text('Badges, $won of ${badges.length}', style: display(22)),
          const SizedBox(height: 12),
          TileGrid(columns: 2, height: 158, children: [
            for (final b in badges)
              Semantics(
                label: '${b.name}. ${b.about}. ${b.done >= b.goal ? 'Earned' : '${b.done} of ${b.goal}'}',
                excludeSemantics: true,
                child: Slab(
                  color: b.done >= b.goal ? AppColors.green : scheme.surfaceContainer,
                  side: b.done >= b.goal ? AppColors.side(AppColors.green) : scheme.outlineVariant,
                  radius: 22,
                  padding: const EdgeInsets.all(12),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Habit.iconNamed(b.icon), size: 28, color: b.done >= b.goal ? AppColors.ink : scheme.onSurfaceVariant),
                    const SizedBox(height: 6),
                    Text(b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(17, color: b.done >= b.goal ? AppColors.ink : null)),
                    Flexible(child: Text(b.about, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: body(14, color: b.done >= b.goal ? AppColors.ink : scheme.onSurfaceVariant).copyWith(height: 1.15))),
                    if (b.done < b.goal) Text('${b.done} of ${b.goal}', style: body(14, weight: FontWeight.w700)),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 22),
          Text(
            'Points: half of each day\'s score, 20 plus one a minute for moving, one per 2.5 minutes of focus, 15 for an urge that passed, 30 for coming back after a missed day and 40 for each weekly quest.',
            style: body(14, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class LevelBar extends StatelessWidget {
  final Game game;
  final Color track;

  const LevelBar(this.game, {super.key, required this.track});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: game.towardsNext),
          duration: Duration(milliseconds: reduceMotion(context) ? 0 : 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 14, color: AppColors.ink, backgroundColor: track),
        ),
      );
}

class Quests extends StatelessWidget {
  final Game game;

  const Quests(this.game, {super.key});

  @override
  Widget build(BuildContext context) => Tile(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('This week', style: display(22)),
          for (final q in game.quests)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(children: [
                Expanded(child: Text(q.label, style: body(16, weight: FontWeight.w600))),
                Semantics(
                  label: '${q.done} of ${q.goal}',
                  child: Row(children: [
                    for (var i = 0; i < q.goal; i++)
                      Container(
                        width: 19,
                        height: 19,
                        margin: const EdgeInsets.only(left: 5),
                        decoration: BoxDecoration(color: i < q.done ? AppColors.green : Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(6)),
                      ),
                  ]),
                ),
              ]),
            ),
        ]),
      );
}
