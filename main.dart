import 'package:flutter/material.dart';
import 'package:voice_chat_app/managers/voice_room_manager.dart';
import 'package:voice_chat_app/screens/room_screen.dart';
import 'package:voice_chat_app/screens/room_screen_with_games_hub.dart';
import 'package:voice_chat_app/screens/room_screen_gift_system.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VoiceChatApp());
}

class VoiceChatApp extends StatefulWidget {
  const VoiceChatApp({super.key});

  @override
  State<VoiceChatApp> createState() => _VoiceChatAppState();
}

class _VoiceChatAppState extends State<VoiceChatApp> {
  late final VoiceRoomManager _roomManager;

  @override
  void initState() {
    super.initState();
    _roomManager = VoiceRoomManager.standalone(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://api.example.com',
      ),
      authToken: const String.fromEnvironment(
        'AUTH_TOKEN',
        defaultValue: 'demo_token',
      ),
      roomId: 'room_901',
      currentUserId: 'host_1',
      currentUserName: 'المشرف',
      isHost: true,
    );
  }

  @override
  void dispose() {
    _roomManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق الدردشة الصوتية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: RoomScreen(manager: _roomManager),
      ),
    );
  }
}
