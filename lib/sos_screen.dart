import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class SosScreen extends StatefulWidget {
  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  bool isActive = false;
  late AnimationController _animationController;
  Animation<double>? _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  void startSOS() async {
    await _player.play(
      AssetSource('sounds/loud-emergency-alarm.mp3'),
      volume: 1.0,
    );

    setState(() {
      isActive = true;
    });
    _animationController.repeat(reverse: true);
  }

  void stopSOS() async {
    await _player.stop();

    setState(() {
      isActive = false;
    });
    _animationController.stop();
    _animationController.reset();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
   if (_pulseAnimation == null) {
      _initializeAnimation();
    }

    return Scaffold(
      backgroundColor: isActive ? Colors.red.shade700 : (
          isDarkMode ? const Color(0xFF0F172A)
              : Colors.grey.shade50),
      appBar: AppBar(
        backgroundColor: Colors.red.shade700,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          'Emergency SOS',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.red.shade900, Colors.red.shade700],
          )
              : (isDarkMode ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ) : null),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation!,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isActive ? _pulseAnimation!.value : 1.0,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isActive
                            ? LinearGradient(
                          colors: [Colors.white, Colors.red.shade50],
                        )
                            : LinearGradient(
                          colors: [Colors.red.shade600, Colors.red.shade800],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isActive
                                ? Colors.white.withOpacity(0.5)
                                : Colors.red.withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: isActive ? stopSOS : startSOS,
                          borderRadius: BorderRadius.circular(110),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isActive ? Icons.stop_circle : Icons.emergency,
                                  size: 80,
                                  color: isActive ? Colors.red.shade700 : Colors.white,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'SOS',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: isActive ? Colors.red.shade700 : Colors.white,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 50),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white.withOpacity(0.2)
                      : (isDarkMode ? Colors.red.shade900.withOpacity(0.3) : Colors.red.shade50),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  isActive ? '🚨 EMERGENCY ACTIVATED' : 'Press to activate emergency',
                  style: TextStyle(
                    fontSize: 16,
                    color: isActive ? Colors.white : (isDarkMode ? Colors.red.shade300 : Colors.red.shade700),
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              if (isActive)
                Text(
                  'Tap button again to stop',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}