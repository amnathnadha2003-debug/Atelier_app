import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_bar_widget.dart';
import '../../services/user_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isSaving = false;

  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      _userService.getUserProfile().first.then((profile) {
        if (profile != null && mounted) {
          setState(() {
            _nameCtrl.text = profile['name'] ?? '';
            _phoneCtrl.text = profile['phone'] ?? '';
            _dobCtrl.text = profile['dob'] ?? '';
          });
        }
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Name cannot be empty',
            style: GoogleFonts.jost(fontSize: 13)),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() => _isSaving = true);
    try {
      await _userService.updateProfile({
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'dob': _dobCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Profile updated!',
              style: GoogleFonts.jost(fontSize: 13)),
          backgroundColor: AppTheme.primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to update profile',
              style: GoogleFonts.jost(fontSize: 13)),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            const AtelierAppBar(showBack: true),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppTheme.primaryGreen, strokeWidth: 2))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Edit Profile',
                              style: GoogleFonts.cormorantGaramond(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryGreen)),
                          const SizedBox(height: 4),
                          Text('Update your personal information',
                              style: GoogleFonts.jost(
                                  fontSize: 13, color: AppTheme.textMedium)),
                          const SizedBox(height: 28),

                          // Avatar with initials
                          Center(
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  _nameCtrl.text.isNotEmpty
                                      ? _nameCtrl.text[0].toUpperCase()
                                      : 'A',
                                  style: GoogleFonts.cormorantGaramond(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          _field('FULL NAME', _nameCtrl, 'Your full name',
                              TextInputType.name),
                          const SizedBox(height: 18),
                          // Email is read-only (managed by Firebase Auth)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('EMAIL ADDRESS'),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F0),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppTheme.borderLight),
                                ),
                                child: Text(
                                  _userService.currentUserEmail,
                                  style: GoogleFonts.jost(
                                      fontSize: 14,
                                      color: AppTheme.textLight),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('Email cannot be changed here.',
                                  style: GoogleFonts.jost(
                                      fontSize: 10,
                                      color: AppTheme.textLight)),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _field('PHONE NUMBER', _phoneCtrl, '077 123 4567',
                              TextInputType.phone),
                          const SizedBox(height: 18),
                          _field('DATE OF BIRTH', _dobCtrl, 'e.g. 15 March 1995',
                              TextInputType.text),
                          const SizedBox(height: 32),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _save,
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white))
                                  : Text('SAVE CHANGES',
                                      style: GoogleFonts.jost(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2)),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint,
      TextInputType type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: type,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Text(text,
        style: GoogleFonts.jost(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppTheme.textMedium));
  }
}
