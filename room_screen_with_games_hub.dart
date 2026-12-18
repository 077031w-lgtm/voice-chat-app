import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/games_hub_manager.dart';
import 'package:voice_chat_app/managers/voice_room_manager.dart';
import 'package:voice_chat_app/screens/room_screen.dart';
import 'package:voice_chat_app/widgets/games_hub_launch_button.dart';
import 'package:voice_chat_app/widgets/games_hub_sheet.dart';
import 'package:voice_chat_app/extensions/room_screen_games_hub_extension.dart';

/// شاشة حاوية (Wrapper Widget) تغلّف [RoomScreen] وتدمج زر ومركز الألعاب
/// ([GamesHubLaunchButton] + [GamesHubBottomSheet] + [RoomScreenGamesHubExtension])
/// دون الحاجة لتعديل ملف room_screen.dart الكبير.
class RoomScreenWithGamesHub extends StatefulWidget {
  /// مدير الغرفة الصوتية المركزي
  final VoiceRoomManager manager;

  /// متحكم مركز الألعاب اختياري (يتم إنشاؤه وإدارته تلقائياً إن لم يُمرَّر)
  final GamesHubController? gamesHubController;

  /// إظهار زر مركز الألعاب العائم فوق شريط التحكم السفلي للغرفة
  final bool showFloatingGamesButton;

  /// محاذاة الزر العائم داخل الشاشة
  final AlignmentGeometry buttonAlignment;

  /// هامش الزر العائم لتجنب التداخل مع شريط التحكم السفلي في RoomScreen
  final EdgeInsetsGeometry buttonPadding;

  /// استدعاء اختياري قبل فتح نافذة مركز الألعاب
  final VoidCallback? onBeforeOpenGamesHub;

  const RoomScreenWithGamesHub({
    super.key,
    required this.manager,
    this.gamesHubController,
    this.showFloatingGamesButton = false,
    this.buttonAlignment = AlignmentDirectional.bottomEnd,
    this.buttonPadding = const EdgeInsetsDirectional.only(end: 16, bottom: 76),
    this.onBeforeOpenGamesHub,
  });

  @override
  State<RoomScreenWithGamesHub> createState() => RoomScreenWithGamesHubState();
}

class RoomScreenWithGamesHubState extends State<RoomScreenWithGamesHub> {
  final GlobalKey<State<RoomScreen>> _roomScreenKey = GlobalKey<State<RoomScreen>>();

  late GamesHubController _gamesHubController;
  late bool _ownsController;

  GamesHubController get gamesHubController => _gamesHubController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.gamesHubController == null;
    _gamesHubController = widget.gamesHubController ??
        GamesHubController(roomManager: widget.manager);
  }

  @override
  void didUpdateWidget(covariant RoomScreenWithGamesHub oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manager != widget.manager && _ownsController) {
      _gamesHubController.dispose();
      _gamesHubController = GamesHubController(roomManager: widget.manager);
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _gamesHubController.dispose();
    }
    super.dispose();
  }

  /// فتح نافذة مركز الألعاب عبر امتداد [RoomScreenGamesHubExtension] أو مباشرةً
  void openGamesHub() {
    widget.onBeforeOpenGamesHub?.call();
    final roomState = _roomScreenKey.currentState;
    if (roomState != null) {
      roomState.openGamesHubModal(_gamesHubController);
    } else {
      GamesHubBottomSheet.show(context, controller: _gamesHubController);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = _roomScreenKey.currentState;
    final Widget launchButton = roomState != null
        ? roomState.buildGamesHubButton(_gamesHubController)
        : GamesHubLaunchButton(
            controller: _gamesHubController,
            onBeforeOpen: () {
              FocusScope.of(context).unfocus();
              widget.onBeforeOpenGamesHub?.call();
            },
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        RoomScreen(
          key: _roomScreenKey,
          manager: widget.manager,
        ),
        if (widget.showFloatingGamesButton)
          SafeArea(
            child: Align(
              alignment: widget.buttonAlignment,
              child: Padding(
                padding: widget.buttonPadding,
                child: launchButton,
              ),
            ),
          ),
      ],
    );
  }
}
