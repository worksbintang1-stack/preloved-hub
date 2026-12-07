import 'package:flutter/material.dart';
import '../models/user.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';

// Halaman profil customer dengan modern design
class CustomerProfileScreen extends StatelessWidget {
  final User user;

  const CustomerProfileScreen({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Modern Header with Gradient
              _buildHeader(),
              
              // Profile Content
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    // Profile Info Card
                    _buildProfileCard(),
                    SizedBox(height: AppSpacing.lg),
                    
                    // Account Info Section
                    _buildAccountSection(),
                    SizedBox(height: AppSpacing.xl),
                    
                    // Logout Button
                    CustomButton(
                      text: 'Keluar',
                      icon: Icons.logout,
                      onPressed: () => _showLogoutDialog(context),
                      fullWidth: true,
                      size: ButtonSize.large,
                      variant: ButtonVariant.outline,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        boxShadow: [AppShadows.md],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.person_outlined,
                  color: AppColors.textOnPrimary,
                  size: 24,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                'Profil Saya',
                style: AppTypography.h3.copyWith(
                  color: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppShadows.lg],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [AppShadows.md],
            ),
            child: Icon(
              Icons.person_outline,
              size: 50,
              color: AppColors.textOnPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          
          // Name
          Text(
            user.name,
            style: AppTypography.h2.copyWith(fontSize: 24),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.xs),
          
          // Role Badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.accent),
            ),
            child: Text(
              user.role == 'customer' ? 'Customer' : 'Admin',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informasi Akun', style: AppTypography.h3),
        SizedBox(height: AppSpacing.md),
        
        // Email Card
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
            boxShadow: [AppShadows.sm],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.email_outlined,
                  color: AppColors.accent,
                  size: 24,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email',
                      style: AppTypography.bodySmall,
                    ),
                    SizedBox(height: 4),
                    Text(
                      user.email,
                      style: AppTypography.labelLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: AppColors.error),
              SizedBox(width: AppSpacing.sm),
              Text('Keluar', style: AppTypography.h4),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin keluar dari akun?',
            style: AppTypography.body,
          ),
          actions: [
            CustomButton(
              text: 'Batal',
              onPressed: () => Navigator.pop(context),
              variant: ButtonVariant.text,
              size: ButtonSize.small,
            ),
            CustomButton(
              text: 'Keluar',
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (route) => false,
                );
              },
              size: ButtonSize.small,
            ),
          ],
        );
      },
    );
  }
}
