import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'webview_screen.dart';

class PinScreen extends StatefulWidget {
  final bool isSetup;

  const PinScreen({super.key, required this.isSetup});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> with SingleTickerProviderStateMixin {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  String _errorMessage = '';
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 12.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

    _checkBiometrics();
    if (!widget.isSetup) {
      Future.delayed(const Duration(milliseconds: 300), _tryBiometric);
    }
  }

  Future<void> _checkBiometrics() async {
    final canUse = await AuthService.canUseBiometrics();
    final enabled = await AuthService.isBiometricEnabled();
    if (mounted) {
      setState(() {
        _biometricAvailable = canUse;
        _biometricEnabled = enabled;
      });
    }
  }

  Future<void> _tryBiometric() async {
    if (!_biometricAvailable) return;
    if (!widget.isSetup && !_biometricEnabled) return;
    final result = await AuthService.authenticateWithBiometrics();
    if (result && mounted) _goToApp();
  }

  void _goToApp() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const WebViewScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _onKeyPress(String digit) {
    final current = _isConfirming ? _confirmPin : _pin;
    if (current.length >= 6) return;

    setState(() {
      _errorMessage = '';
      if (_isConfirming) {
        _confirmPin += digit;
      } else {
        _pin += digit;
      }
    });

    final updated = _isConfirming ? _confirmPin : _pin;
    if (updated.length == 6) {
      Future.delayed(const Duration(milliseconds: 100), _onPinComplete);
    }
  }

  void _onDelete() {
    setState(() {
      _errorMessage = '';
      if (_isConfirming) {
        if (_confirmPin.isNotEmpty) _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
      } else {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  Future<void> _onPinComplete() async {
    if (widget.isSetup) {
      if (!_isConfirming) {
        setState(() => _isConfirming = true);
      } else {
        if (_pin == _confirmPin) {
          await AuthService.setPin(_pin);
          if (_biometricAvailable) {
            _showBiometricOffer();
          } else {
            _goToApp();
          }
        } else {
          _shakeController.forward(from: 0);
          setState(() {
            _errorMessage = 'PINs do not match. Try again.';
            _confirmPin = '';
          });
        }
      }
    } else {
      final valid = await AuthService.verifyPin(_pin);
      if (valid) {
        _goToApp();
      } else {
        _shakeController.forward(from: 0);
        setState(() {
          _errorMessage = 'Incorrect PIN. Try again.';
          _pin = '';
        });
      }
    }
  }

  void _showBiometricOffer() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          'Enable Biometrics?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Use fingerprint or face unlock instead of PIN?',
          style: TextStyle(color: Color(0xA6FFFFFF)),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _goToApp();
            },
            child: const Text('Skip', style: TextStyle(color: Color(0xA6FFFFFF))),
          ),
          TextButton(
            onPressed: () async {
              await AuthService.setBiometricEnabled(true);
              if (mounted) {
                Navigator.pop(context);
                _goToApp();
              }
            },
            child: const Text('Enable', style: TextStyle(color: Color(0xFF9333EA))),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  String get _title {
    if (widget.isSetup) {
      return _isConfirming ? 'Confirm your PIN' : 'Create a PIN';
    }
    return 'Enter your PIN';
  }

  String get _subtitle {
    if (widget.isSetup) {
      return _isConfirming ? 'Re-enter your 6-digit PIN' : 'Choose a 6-digit PIN to secure the app';
    }
    return 'Enter your 6-digit PIN to continue';
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _isConfirming ? _confirmPin : _pin;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.6, 1.0],
            colors: [Color(0xFF6B21A8), Color(0xFF9333EA), Color(0xFFA855F7)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              const Icon(Icons.lock_outline, color: Colors.white, size: 48),
              const SizedBox(height: 20),
              Text(
                _title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _subtitle,
                style: const TextStyle(fontSize: 14, color: Color(0xA6FFFFFF)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (_, child) => Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (i) {
                    final filled = i < currentPin.length;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? Colors.white : Colors.transparent,
                        border: Border.all(
                          color: filled ? Colors.white : const Color(0x80FFFFFF),
                          width: 2,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              if (_errorMessage.isNotEmpty)
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Color(0xFFFFB3B3), fontSize: 13),
                ),
              const Spacer(flex: 1),
              _buildKeypad(),
              if (!widget.isSetup && _biometricAvailable && _biometricEnabled)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextButton.icon(
                    onPressed: _tryBiometric,
                    icon: const Icon(Icons.fingerprint, color: Colors.white70),
                    label: const Text(
                      'Use biometrics',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          _buildKeyRow(['1', '2', '3']),
          const SizedBox(height: 12),
          _buildKeyRow(['4', '5', '6']),
          const SizedBox(height: 12),
          _buildKeyRow(['7', '8', '9']),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildEmptyKey(),
              _buildKey('0'),
              _buildDeleteKey(),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildKeyRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map(_buildKey).toList(),
    );
  }

  Widget _buildKey(String digit) {
    return GestureDetector(
      onTap: () => _onKeyPress(digit),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.15),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteKey() {
    return GestureDetector(
      onTap: _onDelete,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: const Center(
          child: Icon(Icons.backspace_outlined, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  Widget _buildEmptyKey() {
    return const SizedBox(width: 72, height: 72);
  }
}
