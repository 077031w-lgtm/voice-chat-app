import 'dart:math' as math;  
import 'package:flutter/material.dart';  
import 'package:voice_chat_app/managers/luck_wheel_logic.dart';  
import 'package:voice_chat_app/managers/voice_room_manager.dart';  
  
/// مكون واجهة عجلة الحظ التفاعلي المربوط بـ LuckWheelController و VoiceRoomManager  
class LuckyWheelWidget extends StatefulWidget {  
 final LuckWheelController controller;  
 final VoiceRoomManager manager;  
 final double wheelSize;  
 final ValueChanged<LuckWheelSpinOutcome>? onSpinComplete;  
  
 const LuckyWheelWidget({  
 Key? key,  
 required this.controller,  
 required this.manager,  
 this.wheelSize = 240,  
 this.onSpinComplete,  
 }) : super(key: key);  
  
 @override  
 State<LuckyWheelWidget> createState() => _LuckyWheelWidgetState();  
}  
  
class _LuckyWheelWidgetState extends State<LuckyWheelWidget>  
 with SingleTickerProviderStateMixin {  
 late final AnimationController _animController;  
 double _startAngle = 0.0;  
 double _endAngle = 0.0;  
 double _currentAngle = 0.0;  
 bool _isAnimating = false;  
 LuckWheelSpinOutcome? _pendingOutcome;  
  
 @override  
 void initState() {  
 super.initState();  
 _currentAngle = widget.controller.currentAngleRadians;  
 _animController = AnimationController(  
 vsync: this,  
 duration: Duration(milliseconds: widget.controller.config.spinDurationMs),  
 )..addListener(() {  
 setState(() {  
 final eased = Curves.easeOutCubic.transform(_animController.value);  
 _currentAngle = _startAngle + ((_endAngle - _startAngle) * eased);  
 });  
 });  
  
 _animController.addStatusListener((status) {  
 if (status == AnimationStatus.completed) {  
 final outcome = _pendingOutcome;  
 setState(() {  
 _isAnimating = false;  
 _currentAngle = _endAngle % (2 * math.pi);  
 });  
 if (outcome != null) {  
 widget.manager.recordLuckWheelOutcome(outcome);  
 widget.onSpinComplete?.call(outcome);  
 }  
 }  
 });  
 }  
  
 @override  
 void dispose() {  
 _animController.dispose();  
 super.dispose();  
 }  
  
 Future<void> _handleSpinPressed() async {  
 if (_isAnimating || widget.controller.isSpinning) return;  
  
 final outcome = await widget.controller.spin(  
 availableBalance: widget.manager.coinBalance,  
 );  
  
 if (outcome == null || !mounted) return;  
  
 _pendingOutcome = outcome;  
 _startAngle = _currentAngle % (2 * math.pi);  
 _endAngle = outcome.targetAngleRadians;  
  
 _animController.duration =  
 Duration(milliseconds: widget.controller.config.spinDurationMs);  
 setState(() {  
 _isAnimating = true;  
 });  
 _animController.reset();  
 _animController.forward();  
 }  
  
 Color _parseHexColor(String hex) {  
 final clean = hex.replaceFirst('#', '');  
 final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);  
 return Color(value ?? 0xFF7E57C2);  
 }  
  
 @override  
 Widget build(BuildContext context) {  
 return AnimatedBuilder(  
 animation: Listenable.merge([widget.controller, widget.manager]),  
 builder: (context, _) {  
 final config = widget.controller.config;  
 final segments = config.segments;  
 final selectedBet = widget.controller.selectedBetCoins;  
 final canSpin = !_isAnimating &&  
 !widget.controller.isSpinning &&  
 !widget.manager.isRoomEnded &&  
 widget.manager.coinBalance >= selectedBet;  
  
 return Column(  
 mainAxisSize: MainAxisSize.min,  
 children: [  
 // شريط الرصيد والحدود  
 Row(  
 mainAxisAlignment: MainAxisAlignment.spaceBetween,  
 children: [  
 Text(  
 config.title,  
 style: const TextStyle(  
 fontSize: 16,  
 fontWeight: FontWeight.bold,  
 ),  
 ),  
 Chip(  
 avatar: const Icon(  
 Icons.monetization_on,  
 color: Colors.amber,  
 size: 18,  
 ),  
 label: Text('${widget.manager.coinBalance}'),  
 ),  
 ],  
 ),  
 const SizedBox(height: 8),  
  
 // جسم العجلة والمؤشر العلوي  
 SizedBox(  
 width: widget.wheelSize,  
 height: widget.wheelSize + 18,  
 child: Stack(  
 alignment: Alignment.center,  
 children: [  
 Positioned(  
 top: 16,  
 child: Container(  
 width: widget.wheelSize,  
 height: widget.wheelSize,  
 decoration: BoxDecoration(  
 shape: BoxShape.circle,  
 boxShadow: [  
 BoxShadow(  
 color: Colors.deepPurple.withOpacity(0.28),  
 blurRadius: 16,  
 spreadRadius: 2,  
 ),  
 ],  
 border: Border.all(  
 color: Colors.amber.shade600,  
 width: 5,  
 ),  
 ),  
 child: Transform.rotate(  
 angle: _currentAngle,  
 child: CustomPaint(  
 size: Size(widget.wheelSize, widget.wheelSize),  
 painter: _LuckWheelPainter(  
 segments: segments,  
 colorResolver: _parseHexColor,  
 ),  
 ),  
 ),  
 ),  
 ),  
 // زر التدوير المركزي داخل محور العجلة  
 Positioned(  
 top: 16 + (widget.wheelSize / 2) - 30,  
 child: GestureDetector(  
 onTap: canSpin ? _handleSpinPressed : null,  
 child: Container(  
 width: 60,  
 height: 60,  
 decoration: BoxDecoration(  
 shape: BoxShape.circle,  
 gradient: LinearGradient(  
 colors: canSpin  
 ? [Colors.amber.shade400, Colors.orange.shade700]  
 : [Colors.grey.shade400, Colors.grey.shade600],  
 begin: Alignment.topLeft,  
 end: Alignment.bottomRight,  
 ),  
 border: Border.all(color: Colors.white, width: 3),  
 boxShadow: const [  
 BoxShadow(  
 color: Colors.black26,  
 blurRadius: 6,  
 offset: Offset(0, 2),  
 ),  
 ],  
 ),  
 alignment: Alignment.center,  
 child: Text(  
 _isAnimating ? '...' : 'ابدأ',  
 style: const TextStyle(  
 color: Colors.white,  
 fontWeight: FontWeight.bold,  
 fontSize: 15,  
 ),  
 ),  
 ),  
 ),  
 ),  
 // المؤشر العلوي الثابت  
 Positioned(  
 top: 0,  
 child: CustomPaint(  
 size: const Size(28, 24),  
 painter: _WheelPointerPainter(),  
 ),  
 ),  
 ],  
 ),  
 ),  
 const SizedBox(height: 12),  
  
 // اختيار قيمة الرهان السريع  
 Wrap(  
 spacing: 8,  
 alignment: WrapAlignment.center,  
 children: config.quickBets.map((bet) {  
 final isSelected = selectedBet == bet;  
 return ChoiceChip(  
 label: Text('$bet عملة'),  
 selected: isSelected,  
 onSelected: _isAnimating  
 ? null  
 : (_) => widget.controller.selectBet(bet),  
 );  
 }).toList(),  
 ),  
 const SizedBox(height: 12),  
  
 // زر التدوير الرئيسي  
 SizedBox(  
 width: double.infinity,  
 child: ElevatedButton.icon(  
 onPressed: canSpin ? _handleSpinPressed : null,  
 style: ElevatedButton.styleFrom(  
 backgroundColor: Colors.amber.shade600,  
 foregroundColor: Colors.black87,  
 padding: const EdgeInsets.symmetric(vertical: 12),  
 shape: RoundedRectangleBorder(  
 borderRadius: BorderRadius.circular(14),  
 ),  
 ),  
 icon: const Icon(Icons.casino),  
 label: Text(  
 _isAnimating  
 ? 'جاري تدوير العجلة...'  
 : 'تدوير العجلة ($selectedBet عملة)',  
 style: const TextStyle(  
 fontSize: 15,  
 fontWeight: FontWeight.bold,  
 ),  
 ),  
 ),  
 ),  
  
 // عرض نتيجة آخر جولة أو رسالة الخطأ  
 if (!_isAnimating && widget.controller.lastOutcome != null) ...[  
 const SizedBox(height: 10),  
 _buildOutcomeBanner(widget.controller.lastOutcome!),  
 ] else if (widget.controller.lastError != null) ...[  
 const SizedBox(height: 8),  
 Text(  
 widget.controller.lastError!,  
 style: const TextStyle(color: Colors.red, fontSize: 12),  
 textAlign: TextAlign.center,  
 ),  
 ],  
 ],  
 );  
 },  
 );  
 }  
  
 Widget _buildOutcomeBanner(LuckWheelSpinOutcome outcome) {  
 final isWin = outcome.isWin;  
 return Container(  
 width: double.infinity,  
 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),  
 decoration: BoxDecoration(  
 color: isWin ? Colors.green.shade50 : Colors.grey.shade100,  
 borderRadius: BorderRadius.circular(10),  
 border: Border.all(  
 color: isWin ? Colors.green.shade400 : Colors.grey.shade300,  
 ),  
 ),  
 child: Text(  
 isWin  
 ? 'ð مبروك! وقفت العجلة على ${outcome.winningSegment.label} وربحت ${outcome.payoutCoins} عملة!'  
 : 'حظ أوفر في المرة القادمة (${outcome.winningSegment.label})',  
 textAlign: TextAlign.center,  
 style: TextStyle(  
 fontSize: 13,  
 fontWeight: FontWeight.bold,  
 color: isWin ? Colors.green.shade900 : Colors.grey.shade800,  
 ),  
 ),  
 );  
 }  
}  
  
class _LuckWheelPainter extends CustomPainter {  
 final List<WheelSegment> segments;  
 final Color Function(String hex) colorResolver;  
  
 _LuckWheelPainter({  
 required this.segments,  
 required this.colorResolver,  
 });  
  
 @override  
 void paint(Canvas canvas, Size size) {  
 if (segments.isEmpty) return;  
 final radius = size.width / 2;  
 final center = Offset(radius, radius);  
 final sweepAngle = (2 * math.pi) / segments.length;  
 final fillPaint = Paint()..style = PaintingStyle.fill;  
 final borderPaint = Paint()  
 ..style = PaintingStyle.stroke  
 ..color = Colors.white70  
 ..strokeWidth = 1.5;  
  
 // يبدأ الرسم من الأعلى (-pi / 2) ليتوافق تماماً مع معادلة computeLandingAngle  
 const double startOffset = -math.pi / 2;  
  
 for (int i = 0; i < segments.length; i++) {  
 final seg = segments[i];  
 final startAngle = startOffset + (i * sweepAngle);  
 fillPaint.color = colorResolver(seg.colorHex);  
  
 final rect = Rect.fromCircle(center: center, radius: radius);  
 canvas.drawArc(rect, startAngle, sweepAngle, true, fillPaint);  
 canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);  
  
 canvas.save();  
 canvas.translate(center.dx, center.dy);  
 canvas.rotate(startAngle + (sweepAngle / 2));  
  
 final textPainter = TextPainter(  
 text: TextSpan(  
 text: seg.label,  
 style: const TextStyle(  
 color: Colors.white,  
 fontSize: 13,  
 fontWeight: FontWeight.bold,  
 shadows: [  
 Shadow(color: Colors.black45, blurRadius: 2),  
 ],  
 ),  
 ),  
 textDirection: TextDirection.rtl,  
 )..layout();  
  
 textPainter.paint(  
 canvas,  
 Offset(radius * 0.48, -textPainter.height / 2),  
 );  
 canvas.restore();  
 }  
 }  
  
 @override  
 bool shouldRepaint(covariant _LuckWheelPainter oldDelegate) =>  
 oldDelegate.segments != segments;  
}  
  
class _WheelPointerPainter extends CustomPainter {  
 @override  
 void paint(Canvas canvas, Size size) {  
 final paint = Paint()  
 ..color = Colors.redAccent.shade700  
 ..style = PaintingStyle.fill;  
 final shadowPaint = Paint()  
 ..color = Colors.black26  
 ..style = PaintingStyle.fill;  
  
 final path = Path()  
 ..moveTo(size.width / 2, size.height)  
 ..lineTo(0, 0)  
 ..lineTo(size.width, 0)  
 ..close();  
  
 canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint);  
 canvas.drawPath(path, paint);  
 }  
  
 @override  
 bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
