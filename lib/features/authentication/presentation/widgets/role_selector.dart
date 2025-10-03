import 'package:flutter/material.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_strings.dart';
import '../../../../shared/enums/user_type.dart';

typedef UserRole = UserType;

class RoleSelector extends StatelessWidget {
  final UserRole selectedRole;
  final Function(UserRole) onRoleChanged;

  const RoleSelector({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.iAmA,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            // Donor Card
            Expanded(
              child: GestureDetector(
                onTap: () => onRoleChanged(UserRole.donor),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: selectedRole == UserRole.donor
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.trustBlue.withValues(alpha: 0.1),
                              AppColors.trustBlue.withValues(alpha: 0.05),
                            ],
                          )
                        : null,
                    color: selectedRole == UserRole.donor
                        ? null
                        : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selectedRole == UserRole.donor
                          ? AppColors.trustBlue
                          : AppColors.borderGrey.withValues(alpha: 0.3),
                      width: selectedRole == UserRole.donor ? 2 : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: selectedRole == UserRole.donor
                            ? AppColors.trustBlue.withValues(alpha: 0.2)
                            : AppColors.black.withValues(alpha: 0.05),
                        blurRadius: selectedRole == UserRole.donor ? 12 : 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selectedRole == UserRole.donor
                              ? AppColors.trustBlue.withValues(alpha: 0.15)
                              : AppColors.trustBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.person_outline,
                          size: 28,
                          color: selectedRole == UserRole.donor
                              ? AppColors.trustBlue
                              : AppColors.trustBlue.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.donor,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: selectedRole == UserRole.donor
                              ? AppColors.trustBlue
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Supporter',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Recipient Card
            Expanded(
              child: GestureDetector(
                onTap: () => onRoleChanged(UserRole.recipient),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: selectedRole == UserRole.recipient
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.hopeGreen.withValues(alpha: 0.1),
                              AppColors.hopeGreen.withValues(alpha: 0.05),
                            ],
                          )
                        : null,
                    color: selectedRole == UserRole.recipient
                        ? null
                        : AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selectedRole == UserRole.recipient
                          ? AppColors.hopeGreen
                          : AppColors.borderGrey.withValues(alpha: 0.3),
                      width: selectedRole == UserRole.recipient ? 2 : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: selectedRole == UserRole.recipient
                            ? AppColors.hopeGreen.withValues(alpha: 0.2)
                            : AppColors.black.withValues(alpha: 0.05),
                        blurRadius: selectedRole == UserRole.recipient ? 12 : 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selectedRole == UserRole.recipient
                              ? AppColors.hopeGreen.withValues(alpha: 0.15)
                              : AppColors.hopeGreen.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.business_outlined,
                          size: 28,
                          color: selectedRole == UserRole.recipient
                              ? AppColors.hopeGreen
                              : AppColors.hopeGreen.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.recipient,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: selectedRole == UserRole.recipient
                              ? AppColors.hopeGreen
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Organization',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
