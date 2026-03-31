import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/services/pairing_service.dart';
import '../../../core/services/socket_service.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  String? _code;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isLoading = false;
  String? _statusMessage;
  bool? _isLinked;
  String? _linkedName;

  // Patient side
  final _codeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkStatus();
    _setupSocket();
  }

  void _setupSocket() {
    SocketService().on('pairing_success', (data) {
      if (mounted) {
        setState(() {
          _isLinked = true;
          _linkedName = data['patient']?['name'];
        });
        context.read<SessionProvider>().refreshLinkStatus();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final status = await PairingService.getLinkStatus();
    if (status != null && mounted) {
      setState(() {
        _isLinked = status['linked'] == true;
        if (_isLinked == true && status['linkedUser'] != null) {
          _linkedName = status['linkedUser']['name'];
        }
      });
    }
  }

  Future<void> _generateCode() async {
    setState(() => _isLoading = true);
    final result = await PairingService.generateCode();
    setState(() => _isLoading = false);

    if (result != null && mounted) {
      setState(() {
        _code = result['code'];
        _remainingSeconds = 600;
      });
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 0) {
        t.cancel();
        setState(() {
          _code = null;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _redeemCode() async {
    final code = _codeCtrl.text.trim();
    if (code.length != 6) {
      setState(() => _statusMessage = 'Please enter a 6-digit code');
      return;
    }

    setState(() => _isLoading = true);
    final result = await PairingService.redeemCode(code);
    setState(() => _isLoading = false);

    if (result != null && mounted) {
      setState(() {
        _statusMessage = result['message'] ?? 'Linked successfully!';
        _isLinked = true;
        _linkedName = result['caregiver']?['name'] ?? result['patient']?['name'];
      });
      // Update global session state
      context.read<SessionProvider>().refreshLinkStatus();
    } else {
      setState(() => _statusMessage = 'Invalid or expired code. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionProvider>().session;
    final isCaregiver = session?.isCaregiver == true;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Account Linking', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Status Card
            if (_isLinked == true)
              _buildLinkedCard()
            else if (isCaregiver)
              _buildCaregiverView()
            else
              _buildPatientView(),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3), width: 2),
        boxShadow: [BoxShadow(color: AppColors.success.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.link_rounded, color: AppColors.success, size: 40),
          ),
          const SizedBox(height: 20),
          Text('Linked Successfully', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.success)),
          const SizedBox(height: 8),
          Text(
            'Connected to ${_linkedName ?? 'account'}',
            style: GoogleFonts.poppins(fontSize: 15, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCaregiverView() {
    return Column(
      children: [
        Icon(Icons.qr_code_2_rounded, size: 60, color: AppColors.primary.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text(
          'Generate a Pairing Code',
          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'Share this code with the patient to securely link your accounts.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),

        if (_code != null) ...[
          // Code Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              children: [
                Text(
                  _code!,
                  style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer_outlined, size: 16, color: _remainingSeconds < 60 ? AppColors.emergency : AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      'Expires in ${_remainingSeconds ~/ 60}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _remainingSeconds < 60 ? AppColors.emergency : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else ...[
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _generateCode,
              icon: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.vpn_key_rounded),
              label: Text('Generate Code', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPatientView() {
    return Column(
      children: [
        Icon(Icons.link_rounded, size: 60, color: AppColors.primary.withValues(alpha: 0.3)),
        const SizedBox(height: 16),
        Text(
          'Enter Pairing Code',
          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'Ask your caregiver for a 6-digit code to link your accounts.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 32),

        TextFormField(
          controller: _codeCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 8),
          decoration: InputDecoration(
            counterText: '',
            hintText: '••••••',
            hintStyle: GoogleFonts.poppins(fontSize: 32, color: Colors.grey.shade300),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.grey.shade200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _redeemCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: _isLoading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text('Link Account', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ),

        if (_statusMessage != null) ...[
          const SizedBox(height: 20),
          Text(
            _statusMessage!,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _isLinked == true ? AppColors.success : AppColors.emergency,
            ),
          ),
        ],
      ],
    );
  }
}
