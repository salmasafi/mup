import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../home/presentation/views/home_screen.dart';
import '../../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoginSuccess) {
          context.go(HomeScreen.routeName);
        }

        if (state is AuthLoginError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoginLoading;

        return Scaffold(
          body: _buildBody(context, isLoading),
          bottomNavigationBar: _buildBottomBar(),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, bool isLoading) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0E4A5C), // Darker teal-blue
            Color(0xFF0E7490), // Primary
            Color(0xFF06B6D4), // Primary light
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingLarge,
              vertical: Sizes.paddingMedium,
            ),
            child: _buildLoginCard(context, isLoading),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingMedium,
        vertical: Sizes.paddingMedium,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0E4A5C).withValues(alpha: 0.5),
            Color(0xFF0E7490).withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'powered by ',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'MaVoid',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  color: AppColors.primaryLight,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

          // Row(
          //   children: [
          //     Icon(
          //       Icons.headset_mic_outlined,
          //       size: Sizes.smallIconSize,
          //       color: AppColors.primaryLight,
          //     ),
          //     SizedBox(width: Sizes.spacingXSmall),
          //     Text(
          //       'Support',
          //       style: TextStyle(
          //         fontSize: Sizes.fontSizeBody,
          //         color: AppColors.primaryLight,
          //         fontWeight: FontWeight.w500,
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context, bool isLoading) {
    return Container(
      constraints: BoxConstraints(maxWidth: Sizes.maxFormWidth),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingLarge * 1.5,
        vertical: Sizes.paddingLarge * 2,
      ),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 5,
            offset: Offset(0, 15),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: -5,
            offset: Offset(0, 10),
          ),
        ],
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Avatar with glow effect
          Container(
            width: Sizes.avatarSize,
            height: Sizes.avatarSize,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
              border: Border.all(
                color: AppColors.primaryLight.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.person_outline,
              size: Sizes.avatarIconSize,
              color: AppColors.textPrimary,
            ),
          ),

          SizedBox(height: Sizes.paddingLarge * 1.2),

          // Title
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: Sizes.fontSizeTitle * 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: Sizes.paddingSmall),
              
              // Subtitle
              Text(
                'Please sign in to your account',
                style: TextStyle(
                  fontSize: Sizes.fontSizeSubtitle,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),

          SizedBox(height: Sizes.sectionSpacing),

          // EMAIL FIELD
          CustomTextField(
            hintText: 'owner@example.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Email is required';
              }
              return null;
            },
          ),

          SizedBox(height: Sizes.paddingMedium * 1.2),

          // PASSWORD FIELD
          CustomTextField(
            hintText: '••••••••••••',
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: Sizes.iconSize,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),

          SizedBox(height: Sizes.paddingLarge * 1.5),

          // SIGN IN BUTTON
          CustomButton(
            text: 'Sign In',
            isLoading: isLoading,
            onPressed: () {
              context.read<AuthCubit>().login(
                _emailController.text.trim(),
                _passwordController.text.trim(),
              );
            },
          ),

          SizedBox(height: Sizes.paddingLarge),

          // Forgot Password
          TextButton(
            onPressed: () {
              // Handle forgot password
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingMedium,
                vertical: Sizes.paddingSmall,
              ),
            ),
            child: Text(
              'Forgot your password?',
              style: TextStyle(
                fontSize: Sizes.fontSizeBody,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
