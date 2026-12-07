import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'customer_main_screen.dart';
import 'admin_main_screen.dart';
import 'register_screen.dart';

// Halaman login dengan modern professional design
class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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

  void _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Validasi input
    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email dan password harus diisi', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Login dengan API backend
    final user = await AuthService.login(email, password);

    setState(() {
      _isLoading = false;
    });

    if (user != null) {
      // Login berhasil
      if (user.role == 'customer') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerMainScreen(user: user),
          ),
        );
      } else if (user.role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdminMainScreen(user: user),
          ),
        );
      }
    } else {
      _showMessage('Email atau password salah', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo & Brand
                      _buildHeader(),
                      SizedBox(height: AppSpacing.xxl),
                      
                      // Welcome Text
                      _buildWelcomeText(),
                      SizedBox(height: AppSpacing.xl),
                      
                      // Login Form
                      _buildLoginForm(),
                      SizedBox(height: AppSpacing.lg),
                      
                      // Login Button
                      CustomButton(
                        text: 'Masuk',
                        onPressed: _login,
                        isLoading: _isLoading,
                        fullWidth: true,
                        size: ButtonSize.large,
                        icon: Icons.login,
                      ),
                      SizedBox(height: AppSpacing.lg),
                      
                      // Divider
                      _buildDivider(),
                      SizedBox(height: AppSpacing.lg),
                      
                      // Register Link
                      _buildRegisterLink(),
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
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [AppShadows.lg],
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 50,
            color: AppColors.textOnPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        // Brand Name
        Text(
          'PRELOVED HUB',
          style: AppTypography.h2.copyWith(
            color: AppColors.primary,
            letterSpacing: 2,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Marketplace Barang Preloved Berkualitas',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textLight,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat Datang Kembali',
          style: AppTypography.h3,
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Masuk untuk melanjutkan ke dashboard Anda',
          style: AppTypography.body,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        // Email Input
        CustomInput(
          controller: _emailController,
          label: 'Email',
          hint: 'nama@email.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: AppSpacing.md),
        
        // Password Input
        CustomInput(
          controller: _passwordController,
          label: 'Password',
          hint: 'Masukkan password Anda',
          prefixIcon: Icons.lock_outline,
          suffixIcon: _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
          onSuffixIconPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
          obscureText: !_isPasswordVisible,
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.divider)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'ATAU',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textLight,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.divider)),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Belum punya akun? ',
            style: AppTypography.body,
          ),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RegisterScreen()),
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                'Daftar Sekarang',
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
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
