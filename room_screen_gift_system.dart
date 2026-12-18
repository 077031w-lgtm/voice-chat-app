import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/gift_system_manager.dart';
import 'package:voice_chat_app/managers/voice_room_manager.dart';
import 'package:voice_chat_app/screens/room_screen.dart';
import 'package:voice_chat_app/widgets/gift_center_sheet.dart';

/// امتداد ربط نظام الهدايا بشاشة الغرفة الصوتية (RoomScreen) دون تضخيم الكود الأساسي
extension RoomScreenGiftSystemExtension on State<RoomScreen> {
  /// بناء زر فتح مركز الهدايا الملكي لشريط التحكم السفلي في RoomScreen
  Widget buildGiftCenterButton(
    GiftSystemController controller, {
    VoidCallback? onBeforeOpen,
  }) {
    return GiftCenterLaunchButton(
      controller: controller,
      onBeforeOpen: () {
        FocusScope.of(context).unfocus();
        onBeforeOpen?.call();
      },
    );
  }

  /// فتح نافذة مركز الهدايا الملكي مع تحديد المقعد المستهدف تلقائياً عند النقر على متحدث
  Future<void> openGiftCenterModal(
    GiftSystemController controller, {
    int? targetSeatId,
  }) {
    return GiftCenterBottomSheet.show(
      context,
      controller: controller,
      initialSeatId: targetSeatId,
    );
  }
}

/// غلاف جاهز يجمع شاشة الغرفة مع مركز الهدايا وبانر المؤثرات المتتالية (Combo & Queue)
class RoomScreenWithGiftSystem extends StatefulWidget {
  final VoiceRoomManager manager;
  final GiftSystemController? giftController;
  final bool showFloatingGiftButton;

  const RoomScreenWithGiftSystem({
    super.key,
    required this.manager,
    this.giftController,
    this.showFloatingGiftButton = true,
  });

  @override
  State<RoomScreenWithGiftSystem> createState() =>
      _RoomScreenWithGiftSystemState();
}

class _RoomScreenWithGiftSystemState extends State<RoomScreenWithGiftSystem> {
  late GiftSystemController _giftController;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.giftController == null;
    _giftController =
        widget.giftController ?? GiftSystemController(roomManager: widget.manager);
  }

  @override
  void didUpdateWidget(covariant RoomScreenWithGiftSystem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manager != widget.manager && _ownsController) {
      _giftController.dispose();
      _giftController = GiftSystemController(roomManager: widget.manager);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _giftController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RoomScreen(manager: widget.manager),
        Positioned(
          top: 72,
          left: 16,
          right: 16,
          child: GiftEffectOverlayBanner(controller: _giftController),
        ),
        if (widget.showFloatingGiftButton)
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, bottom: 76),
                child: GiftCenterLaunchButton(controller: _giftController),
              ),
            ),
          ),
      ],
    );
  }
}
