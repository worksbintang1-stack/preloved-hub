import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  String _selectedRole = 'customer'; // default role

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Validasi input
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showMessage('Semua field harus diisi', isError: true);
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Password tidak sama', isError: true);
      return;
    }

    if (password.length < 3) {
      _showMessage('Password minimal 3 karakter', isError: true);
      return;
    }

    if (!email.contains('@')) {
      _showMessage('Format email tidak valid', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Register dengan API backend
    final result = await AuthService.register(
      name: name,
      email: email,
      password: password,
      role: _selectedRole,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      _showMessage('Registrasi berhasil! Silakan login', isError: false);
      
      // Kembali ke login screen setelah 2 detik
      await Future.delayed(Duration(seconds: 2));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    } else {
      _showMessage(result['message'] ?? 'Registrasi gagal', isError: true);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        margin: EdgeInsets.all(AppSpacing.md),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(isDesktop ? AppSpacing.xxl : AppSpacing.lg),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  constraints: BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      _buildHeader(),
                      SizedBox(height: AppSpacing.xl),
                      
                      // Form Fields
                      CustomInput(
                        controller: _nameController,
                        label: 'Nama Lengkap',
                        hint: 'Masukkan nama lengkap',
                        prefixIcon: Icons.person_outline,
                      ),
                      SizedBox(height: AppSpacing.md),
                      
                      CustomInput(
                        controller: _emailController,
                        label: 'Email',
                        hint: 'nama@email.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: AppSpacing.md),
                      
                      // Role Selector
                      _buildRoleSelector(),
                      SizedBox(height: AppSpacing.md),
                      
                      // Password Input
                      CustomInput(
                        controller: _passwordController,
                        label: 'Password',
                        hint: 'Minimal 3 karakter',
                        prefixIcon: Icons.lock_outline,
                        suffixIcon: _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        onSuffixIconPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        obscureText: !_isPasswordVisible,
                      ),
                      SizedBox(height: AppSpacing.md),
                      
                      // Confirm Password Input
                      CustomInput(
                        controller: _confirmPasswordController,
                        label: 'Konfirmasi Password',
                        hint: 'Masukkan password lagi',
                        prefixIcon: Icons.lock_outline,
                        suffixIcon: _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        onSuffixIconPressed: () {
                          setState(() {
                            _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                          });
                        },
                        obscureText: !_isConfirmPasswordVisible,
                      ),
                      SizedBox(height: AppSpacing.lg),
                      
                      // Register Button
                      CustomButton(
                        text: 'Daftar Sekarang',
                        onPressed: _register,
                        isLoading: _isLoading,
                        fullWidth: true,
                        size: ButtonSize.large,
                        icon: Icons.person_add,
                      ),
                      SizedBox(height: AppSpacing.md),
                      
                      // Login Link
                      _buildLoginLink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [AppShadows.lg],
          ),
          child: Icon(
            Icons.person_add_outlined,
            size: 50,
            color: AppColors.textOnPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          'Buat Akun Baru',
          style: AppTypography.h3,
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Daftar untuk memulai berbelanja',
          style: AppTypography.body,
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Sebagai',
          style: AppTypography.labelLarge,
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _buildRoleOption(
                role: 'customer',
                icon: Icons.shopping_bag_outlined,
                title: 'Customer',
                subtitle: 'Pembeli',
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildRoleOption(
                role: 'admin',
                icon: Icons.admin_panel_settings_outlined,
                title: 'Admin',
                subtitle: 'Pengelola',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRoleOption({
    required String role,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedRole == role;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 2,
          ),
          boxShadow: isSelected ? [AppShadows.sm] : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 36,
              color: isSelected ? AppColors.textOnPrimary : AppColors.primary,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.labelLarge.copyWith(
                color: isSelected ? AppColors.textOnPrimary : AppColors.textPrimary,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: AppTypography.bodySmall.copyWith(
                color: isSelected ? AppColors.textOnPrimary.withOpacity(0.8) : AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Sudah punya akun? ',
            style: AppTypography.body,
          ),
          InkWell(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                'Masuk Di Sini',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.accent,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
