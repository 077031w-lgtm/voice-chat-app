import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/gift_system_manager.dart';
import 'package:voice_chat_app/managers/voice_room_manager.dart';

// ============================================================================
// 1. زر فتح مركز الهدايا في شريط الغرفة (GiftCenterLaunchButton)
// ============================================================================

class GiftCenterLaunchButton extends StatelessWidget {
  final GiftSystemController controller;
  final VoidCallback? onBeforeOpen;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const GiftCenterLaunchButton({
    super.key,
    required this.controller,
    this.onBeforeOpen,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.roomManager]),
      builder: (context, _) {
        final isRoomEnded = controller.roomManager.isRoomEnded;
        final hasRecipients = controller.eligibleRecipientSeats.isNotEmpty;
        final isDisabled = isRoomEnded || !hasRecipients;

        return ElevatedButton.icon(
          onPressed: isDisabled
              ? null
              : () {
                  onBeforeOpen?.call();
                  GiftCenterBottomSheet.show(context, controller: controller);
                },
          icon: const Icon(Icons.card_giftcard, size: 19),
          label: const Text(
            'الهدايا',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? Colors.pinkAccent.shade400,
            foregroundColor: foregroundColor ?? Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// 2. نافذة مركز الهدايا المتكاملة (GiftCenterBottomSheet)
// ============================================================================

class GiftCenterBottomSheet extends StatelessWidget {
  final GiftSystemController controller;

  const GiftCenterBottomSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show(
    BuildContext context, {
    required GiftSystemController controller,
    int? initialSeatId,
  }) {
    if (initialSeatId != null) {
      controller.selectTargetSeat(initialSeatId);
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => GiftCenterBottomSheet(controller: controller),
    );
  }

  String _categoryTitle(GiftCategory category) {
    switch (category) {
      case GiftCategory.standard:
        return 'هدايا عادية';
      case GiftCategory.maxLuck:
        return 'ماكس الحظ';
      case GiftCategory.cp:
        return 'هدايا CP';
      case GiftCategory.countryFlag:
        return 'دولة العلم';
    }
  }

  IconData _categoryIcon(GiftCategory category) {
    switch (category) {
      case GiftCategory.standard:
        return Icons.redeem;
      case GiftCategory.maxLuck:
        return Icons.auto_awesome;
      case GiftCategory.cp:
        return Icons.favorite;
      case GiftCategory.countryFlag:
        return Icons.flag;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.roomManager]),
      builder: (context, _) {
        final manager = controller.roomManager;
        final recipients = controller.eligibleRecipientSeats;
        final targetSeat = controller.resolvedTargetSeat;
        final gifts = controller.filteredGifts;
        final selectedGift = controller.selectedGift;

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
                maxHeight: MediaQuery.of(context).size.height * 0.84,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. الرأس: العنوان + رصيد العملات + زر الشحن السريع
                    Row(
                      children: [
                        const Icon(Icons.card_giftcard, color: Colors.pinkAccent),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'مركز الهدايا الملكي',
                            style: TextStyle(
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
                          label: Text(
                            '${manager.coinBalance}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'شحن 500 عملة',
                          icon: const Icon(Icons.add_circle, color: Colors.amber),
                          onPressed: manager.isRoomEnded
                              ? null
                              : () => manager.topUpCoins(500),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // 2. شريط اختيار المتحدث المستلم (المقاعد المشغولة)
                    if (recipients.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'لا يوجد متحدثون على المقاعد حالياً لاستلام الهدايا',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      )
                    else ...[
                      const Text(
                        'إرسال إلى المتحدث:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: recipients.map((seat) {
                            final isSelected = targetSeat?.id == seat.id;
                            final charm = manager.getCharmPointsForSeat(seat.id);
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: ChoiceChip(
                                avatar: CircleAvatar(
                                  radius: 11,
                                  backgroundColor: isSelected
                                      ? Colors.pinkAccent
                                      : Colors.blueGrey.shade200,
                                  child: Text(
                                    '${seat.id}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                label: Text(
                                  charm > 0
                                      ? '${seat.userName ?? "متحدث"} (✨$charm)'
                                      : (seat.userName ?? 'متحدث #${seat.id}'),
                                ),
                                selected: isSelected,
                                onSelected: (_) =>
                                    controller.selectTargetSeat(seat.id),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    // 3. تبويبات فئات الهدايا الأربع (عادية، ماكس الحظ، CP، دولة العلم)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: GiftCategory.values.map((category) {
                          final selected =
                              controller.selectedCategory == category;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              avatar: Icon(
                                _categoryIcon(category),
                                size: 16,
                                color: selected
                                    ? Colors.white
                                    : Colors.pinkAccent,
                              ),
                              label: Text(_categoryTitle(category)),
                              selected: selected,
                              selectedColor: Colors.pinkAccent,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) =>
                                  controller.setCategory(category),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // 4. لوحات السياق الخاصة بكل نوع هدية
                    if (controller.selectedCategory == GiftCategory.maxLuck)
                      _buildMaxLuckInfoBanner(selectedGift),

                    if (controller.selectedCategory == GiftCategory.cp)
                      _buildCpLeaderboardSection(manager, targetSeat),

                    if (controller.selectedCategory == GiftCategory.countryFlag)
                      _buildCountryFlagSection(manager),

                    const Divider(height: 18),

                    // 5. شبكة الهدايا حسب الفئة المختارة
                    if (gifts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text('لا توجد هدايا متاحة في هذا التصنيف حالياً'),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: gifts.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.86,
                        ),
                        itemBuilder: (context, index) {
                          final gift = gifts[index];
                          final isSelected = selectedGift?.id == gift.id;
                          return _GiftGridTile(
                            gift: gift,
                            isSelected: isSelected,
                            countryFlagOverride:
                                gift.category == GiftCategory.countryFlag &&
                                        gift.countryCode == null
                                    ? controller.selectedCountry.flagEmoji
                                    : null,
                            onTap: () => controller.selectGift(gift.id),
                          );
                        },
                      ),

                    if (controller.lastError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        controller.lastError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // 6. شريط الكمية السريعة (Combo) وزر الإرسال
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: kGiftComboQuantities.map((qty) {
                                final isQtySelected =
                                    controller.selectedQuantity == qty;
                                return Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: ChoiceChip(
                                    label: Text('×$qty'),
                                    selected: isQtySelected,
                                    onSelected: (_) =>
                                        controller.setQuantity(qty),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: controller.canSend
                              ? () => controller.sendSelectedGift()
                              : null,
                          icon: controller.isSending
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send, size: 18),
                          label: Text(
                            controller.isSending
                                ? 'جاري الإرسال...'
                                : 'إرسال (${controller.totalSelectedCost})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMaxLuckInfoBanner(VirtualGift? gift) {
    final multipliers = gift?.luckMultipliers ?? const [2.0, 5.0, 10.0, 50.0];
    final formatted = multipliers
        .where((m) => m > 0)
        .map((m) => '×${m.truncateToDouble() == m ? m.toInt() : m}')
        .join(' • ');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade100, Colors.orange.shade100],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Text('🎰', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              formatted.isNotEmpty
                  ? 'هدايا ماكس الحظ: فرصة ربح مضاعفات فورية ($formatted)'
                  : 'هدايا ماكس الحظ: فرصة ربح جوائز ومضاعفات عملات فورية!',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCpLeaderboardSection(
    VoiceRoomManager manager,
    Seat? targetSeat,
  ) {
    final topPairs = manager.sortedCpLeaderboard;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.pink.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pink.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.pink, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  targetSeat != null
                      ? 'شريك CP المستهدف: ${targetSeat.userName ?? "المتحدث"}'
                      : 'اختر متحدثاً لتعزيز نقاط المودة CP بينكما',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink.shade900,
                  ),
                ),
              ),
            ],
          ),
          if (topPairs.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'أعلى ثنائي CP: ${topPairs.first.userAName} ❤️ ${topPairs.first.userBName} • المستوى ${topPairs.first.level} (${topPairs.first.affinityScore} نقطة)',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.pink.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCountryFlagSection(VoiceRoomManager manager) {
    final leaderboard = manager.countryFlagLeaderboard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: controller.countries.map((country) {
              final isSelected =
                  controller.selectedCountryCode == country.code;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: FilterChip(
                  label: Text('${country.flagEmoji} ${country.name}'),
                  selected: isSelected,
                  onSelected: (_) => controller.selectCountry(country.code),
                ),
              );
            }).toList(),
          ),
        ),
        if (leaderboard.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'صدارة الأعلام: ${leaderboard.take(3).map((e) => "${e.flagEmoji} ${e.countryName} (${e.totalScore})").join("  •  ")}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.teal.shade900,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _GiftGridTile extends StatelessWidget {
  final VirtualGift gift;
  final bool isSelected;
  final String? countryFlagOverride;
  final VoidCallback onTap;

  const _GiftGridTile({
    required this.gift,
    required this.isSelected,
    this.countryFlagOverride,
    required this.onTap,
  });

  String? get _badgeLabel {
    switch (gift.category) {
      case GiftCategory.standard:
        return gift.tier == GiftTier.luxury ? 'فاخر' : null;
      case GiftCategory.maxLuck:
        if (gift.luckMultipliers.isNotEmpty) {
          final maxMult = gift.luckMultipliers.reduce(
            (a, b) => a > b ? a : b,
          );
          return 'حتى ×${maxMult.truncateToDouble() == maxMult ? maxMult.toInt() : maxMult}';
        }
        return 'حظ';
      case GiftCategory.cp:
        return gift.cpBonusPoints > 0 ? '+${gift.cpBonusPoints} CP' : 'CP';
      case GiftCategory.countryFlag:
        return countryFlagOverride ?? 'علم';
    }
  }

  @override
  Widget build(BuildContext context) {
    final badge = _badgeLabel;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? gift.accentColor.withOpacity(0.14)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? gift.accentColor : Colors.grey.shade300,
            width: isSelected ? 2.2 : 1.0,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    countryFlagOverride ?? gift.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    gift.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        size: 12,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${gift.coinCost}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (badge != null)
              Positioned(
                top: 0,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: gift.accentColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. طبقة عرض المؤثرات والبانر المتحرك للهدايا (GiftEffectOverlayBanner)
// ============================================================================

class GiftEffectOverlayBanner extends StatelessWidget {
  final GiftSystemController controller;

  const GiftEffectOverlayBanner({
    super.key,
    required this.controller,
  });

  String _subtitleForTransaction(GiftTransaction tx) {
    switch (tx.gift.category) {
      case GiftCategory.standard:
        return 'هدية مميزة إلى المقعد #${tx.receiverSeatId}';
      case GiftCategory.maxLuck:
        if (tx.luckRewardCoins > 0) {
          return 'ربح ماكس الحظ +${tx.luckRewardCoins} عملة (×${tx.luckMultiplierAwarded ?? 1})!';
        }
        return 'هدية ماكس الحظ إلى المقعد #${tx.receiverSeatId}';
      case GiftCategory.cp:
        final pts = tx.cpPointsAwarded > 0 ? tx.cpPointsAwarded : tx.totalCoins;
        return 'تعزيز ثنائي CP +$pts نقطة مودة ❤️';
      case GiftCategory.countryFlag:
        final country = tx.countryName ?? tx.countryCode ?? 'الدولة';
        final score =
            tx.countryScoreAdded > 0 ? tx.countryScoreAdded : tx.totalCoins;
        return 'دعم علم $country (+$score نقطة)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tx = controller.activeEffect;
        if (tx == null) return const SizedBox.shrink();

        return GestureDetector(
          onTap: controller.dismissActiveEffect,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(24),
            color: tx.gift.accentColor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Text(
                    tx.gift.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tx.senderName} أرسل ${tx.gift.name} ×${tx.quantity} إلى ${tx.receiverName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          _subtitleForTransaction(tx),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.comboStreakCount > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'COMBO ×${controller.comboStreakCount}',
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
