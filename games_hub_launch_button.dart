import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/games_hub_manager.dart';
import 'package:voice_chat_app/widgets/games_hub_sheet.dart';

/// مكون زر تشغيل مركز الألعاب المستقل (Games Hub Launch Button)
/// مصمم ليكون معزولاً بالكامل وجاهزاً للدمج المباشر في شريط التحكم السفلي لشاشة الغرفة (RoomScreen).
class GamesHubLaunchButton extends StatefulWidget {
  /// المتحكم المستقل لإدارة مركز الألعاب
  final GamesHubController controller;

  /// استدعاء اختياري قبل فتح نافذة مركز الألعاب (مثل إغلاق لوحة المفاتيح أو تتبع التحليلات)
  final VoidCallback? onBeforeOpen;

  /// إجراء مخصص عند الضغط (في حال عدم تمريره يتم فتح GamesHubBottomSheet تلقائياً)
  final VoidCallback? onOpenHub;

  /// إظهار شارة عدد الألعاب المتاحة
  final bool showGamesBadge;

  /// إظهار شارة الألعاب الجديدة عند توفر لعبة جديدة مسجلة في المركز
  final bool showNewIndicator;

  /// تعطيل الزر تلقائياً عند انتهاء الغرفة الصوتية
  final bool disableWhenRoomEnded;

  /// تخصيص لون الخلفية الأساسي للزر
  final Color? backgroundColor;

  /// تخصيص لون النص والأيقونة
  final Color? foregroundColor;

  /// الحشو الداخلي للزر ليتناسق مع بقية أزرار شريط التحكم في RoomScreen
  final EdgeInsetsGeometry padding;

  const GamesHubLaunchButton({
    super.key,
    required this.controller,
    this.onBeforeOpen,
    this.onOpenHub,
    this.showGamesBadge = true,
    this.showNewIndicator = true,
    this.disableWhenRoomEnded = true,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });

  @override
  State<GamesHubLaunchButton> createState() => _GamesHubLaunchButtonState();
}

class _GamesHubLaunchButtonState extends State<GamesHubLaunchButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinAnimController;

  @override
  void initState() {
    super.initState();
    _spinAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.controller.isAnyGameBusy) {
      _spinAnimController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant GamesHubLaunchButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _syncAnimation(widget.controller.isAnyGameBusy);
    }
  }

  void _syncAnimation(bool isBusy) {
    if (isBusy) {
      if (!_spinAnimController.isAnimating) {
        _spinAnimController.repeat();
      }
    } else {
      if (_spinAnimController.isAnimating) {
        _spinAnimController.stop();
        _spinAnimController.reset();
      }
    }
  }

  @override
  void dispose() {
    _spinAnimController.dispose();
    super.dispose();
  }

  void _handlePressed(BuildContext context) {
    widget.onBeforeOpen?.call();
    if (widget.onOpenHub != null) {
      widget.onOpenHub!();
    } else {
      GamesHubBottomSheet.show(context, controller: widget.controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isBusy = widget.controller.isAnyGameBusy;
        final isRoomEnded = widget.controller.roomManager.isRoomEnded;
        final gamesCount = widget.controller.allGames.length;
        final hasNewGame = widget.controller.allGames.any((g) => g.isNew);
        final currentGame = widget.controller.activeGame;

        _syncAnimation(isBusy);

        final isDisabled = widget.disableWhenRoomEnded && isRoomEnded;
        final baseBg = widget.backgroundColor ?? Colors.deepPurple;
        final effectiveBg = isBusy ? Colors.amber.shade800 : baseBg;
        final effectiveFg = widget.foregroundColor ?? Colors.white;

        final String buttonLabel;
        if (isBusy) {
          buttonLabel = currentGame != null
              ? 'جاري اللعب (' + currentGame.title + ')...'
              : 'جولة جارية...';
        } else {
          buttonLabel = 'مركز الألعاب';
        }

        final Widget iconWidget = isBusy
            ? RotationTransition(
                turns: _spinAnimController,
                child: const Icon(Icons.autorenew, size: 19),
              )
            : const Icon(Icons.sports_esports, size: 19);

        final Widget badgedIcon = Badge(
          isLabelVisible: widget.showGamesBadge && gamesCount > 0,
          backgroundColor:
              (widget.showNewIndicator && hasNewGame) ? Colors.teal : Colors.amber.shade700,
          textColor: Colors.white,
          label: Text(
            gamesCount.toString(),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
          child: iconWidget,
        );

        return Semantics(
          button: true,
          enabled: !isDisabled,
          label: 'فتح مركز ألعاب الغرفة (' + gamesCount.toString() + ' ألعاب متاحة)',
          child: ElevatedButton.icon(
            onPressed: isDisabled ? null : () => _handlePressed(context),
            icon: badgedIcon,
            label: Text(
              buttonLabel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: effectiveBg,
              foregroundColor: effectiveFg,
              disabledBackgroundColor: Colors.grey.shade400,
              disabledForegroundColor: Colors.white70,
              elevation: isBusy ? 4 : 2,
              padding: widget.padding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        );
      },
    );
  }
}