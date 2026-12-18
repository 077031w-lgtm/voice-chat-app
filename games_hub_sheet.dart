import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/games_hub_manager.dart';
import 'package:voice_chat_app/managers/voice_room_manager.dart';
import 'package:voice_chat_app/widgets/lucky_wheel_widget.dart';

/// النافذة المنبثقة المستقلة لمركز إدارة الألعاب (Games Hub)
class GamesHubBottomSheet extends StatelessWidget {
  final GamesHubController controller;

  const GamesHubBottomSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show(
    BuildContext context, {
    required GamesHubController controller,
  }) {
    controller.setHubOpen(true);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => GamesHubBottomSheet(controller: controller),
    ).whenComplete(() => controller.setHubOpen(false));
  }

  String _categoryLabel(RoomGameCategory cat) {
    switch (cat) {
      case RoomGameCategory.all:
        return 'الكل';
      case RoomGameCategory.luck:
        return 'ألعاب الحظ';
      case RoomGameCategory.roulette:
        return 'الروليت';
      case RoomGameCategory.maxLuck:
        return 'ماكس الحظ';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final manager = controller.roomManager;
        final activeGame = controller.activeGame;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 14,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.82,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (activeGame != null)
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                            tooltip: 'العودة لقائمة الألعاب',
                            onPressed: controller.closeActiveGame,
                          )
                        else
                          const Icon(Icons.sports_esports, color: Colors.deepPurple),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            activeGame?.title ?? 'مركز ألعاب الغرفة (Games Hub)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Chip(
                          avatar: const Icon(
                            Icons.monetization_on,
                            color: Colors.amber,
                            size: 18,
                          ),
                          label: Text('${manager.coinBalance}'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    if (activeGame != null)
                      _buildActiveGameView(context, activeGame)
                    else
                      _buildLobbyView(context, manager),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLobbyView(BuildContext context, VoiceRoomManager manager) {
    final games = controller.filteredGames;
    const quickBets = [10, 50, 100, 500];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: RoomGameCategory.values.map((cat) {
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(
                  label: Text(_categoryLabel(cat)),
                  selected: controller.selectedCategory == cat,
                  onSelected: (_) => controller.setCategory(cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.amber.shade100, Colors.orange.shade100],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'جائزة الجاكبوت الكبرى: ${manager.maxLuckJackpotPool} عملة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: quickBets.map((bet) {
            return ChoiceChip(
              label: Text('$bet عملة'),
              selected: controller.selectedBetCoins == bet,
              onSelected: (_) => controller.setSelectedBet(bet),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: games.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final game = games[index];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => controller.openGame(game.id),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: game.accentColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: game.accentColor.withOpacity(0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(game.emoji, style: const TextStyle(fontSize: 30)),
                        if (game.isNew)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'جديد',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      game.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        game.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => controller.openGame(game.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: game.accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'دخول اللعبة',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (manager.gameHistory.isNotEmpty) ...[
          const Divider(height: 20),
          Text(
            'آخر نتيجة: ${manager.gameHistory.first.playerName} في ${manager.gameHistory.first.gameName} — ربح ${manager.gameHistory.first.payoutCoins} عملة (×${manager.gameHistory.first.multiplier})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }

  Widget _buildActiveGameView(BuildContext context, GameHubEntry entry) {
    if (entry.viewBuilder != null) {
      return entry.viewBuilder!(context, controller);
    }

    switch (entry.id) {
      case 'game_luck_wheel':
        return LuckyWheelWidget(
          controller: controller.luckWheelController,
          manager: controller.roomManager,
        );
      case 'game_roulette':
        return RouletteGameView(controller: controller.rouletteController);
      default:
        return _QuickServerGameView(
          entry: entry,
          controller: controller,
        );
    }
  }
}

/// واجهة لعبة الروليت الأوروبي المدمجة داخل مركز الألعاب
class RouletteGameView extends StatelessWidget {
  final RouletteGameController controller;

  const RouletteGameView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final lastNum = controller.lastWinningNumber;
        final lastColor = lastNum != null
            ? RouletteGameController.colorForNumber(lastNum)
            : null;
        final badgeColor = lastColor == 'green'
            ? Colors.green.shade700
            : (lastColor == 'red' ? Colors.red.shade700 : Colors.black87);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: badgeColor,
                  border: Border.all(color: Colors.amber, width: 4),
                ),
                alignment: Alignment.center,
                child: Text(
                  controller.isSpinning
                      ? '...'
                      : (lastNum != null ? '$lastNum' : '0-36'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'اختر نوع الرهان:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('🔴 أحمر (×2)'),
                  selected: controller.selectedBetType == RouletteBetType.red,
                  onSelected: (_) => controller.selectBetType(RouletteBetType.red),
                ),
                ChoiceChip(
                  label: const Text('⚫ أسود (×2)'),
                  selected: controller.selectedBetType == RouletteBetType.black,
                  onSelected: (_) => controller.selectBetType(RouletteBetType.black),
                ),
                ChoiceChip(
                  label: const Text('🟢 صفر 0 (×14)'),
                  selected: controller.selectedBetType == RouletteBetType.greenZero,
                  onSelected: (_) =>
                      controller.selectBetType(RouletteBetType.greenZero),
                ),
                ChoiceChip(
                  label: const Text('زوجي (×2)'),
                  selected: controller.selectedBetType == RouletteBetType.even,
                  onSelected: (_) => controller.selectBetType(RouletteBetType.even),
                ),
                ChoiceChip(
                  label: const Text('فردي (×2)'),
                  selected: controller.selectedBetType == RouletteBetType.odd,
                  onSelected: (_) => controller.selectBetType(RouletteBetType.odd),
                ),
                ChoiceChip(
                  label: Text('رقم #${controller.selectedStraightNumber} (×35)'),
                  selected: controller.selectedBetType == RouletteBetType.straight,
                  onSelected: (_) =>
                      controller.selectBetType(RouletteBetType.straight),
                ),
              ],
            ),
            if (controller.selectedBetType == RouletteBetType.straight) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('الرقم المختار (0 - 36): '),
                  Expanded(
                    child: Slider(
                      min: 0,
                      max: 36,
                      divisions: 36,
                      value: controller.selectedStraightNumber.toDouble(),
                      label: '${controller.selectedStraightNumber}',
                      onChanged: (v) =>
                          controller.selectStraightNumber(v.round()),
                    ),
                  ),
                  Text(
                    '${controller.selectedStraightNumber}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.isSpinning ? null : controller.spin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.casino),
              label: Text(
                controller.isSpinning
                    ? 'تدور كرة الروليت...'
                    : 'تدوير الروليت (${controller.selectedBetCoins} عملة)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (controller.lastOutcome != null && !controller.isSpinning) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: controller.lastOutcome!.isWin
                      ? Colors.green.shade50
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  controller.lastOutcome!.isWin
                      ? '🎉 الرقم الفائز ${controller.lastOutcome!.winningNumber} — ربحت ${controller.lastOutcome!.payoutCoins} عملة!'
                      : 'الرقم الفائز ${controller.lastOutcome!.winningNumber} — حظ أوفر في الجولة القادمة',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            if (controller.lastError != null) ...[
              const SizedBox(height: 8),
              Text(
                controller.lastError!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _QuickServerGameView extends StatelessWidget {
  final GameHubEntry entry;
  final GamesHubController controller;

  const _QuickServerGameView({
    required this.entry,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final manager = controller.roomManager;
    return Column(
      children: [
        Text(entry.emoji, style: const TextStyle(fontSize: 54)),
        const SizedBox(height: 8),
        Text(
          entry.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: manager.isGamePlaying
                ? null
                : () => controller.playQuickServerGame(entry.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: entry.accentColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(
              manager.isGamePlaying
                  ? 'جاري السحب...'
                  : 'ابدأ الجولة (${controller.selectedBetCoins} عملة)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
