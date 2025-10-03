import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'donor_home_screen.dart';
import 'donor_requests_screen.dart';
import 'donor_volunteer_screen.dart';
import 'donor_profile_screen.dart';
import '../widgets/bottom_navigation.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';

class DonorDashboard extends StatefulWidget {
  const DonorDashboard({super.key});

  @override
  State<DonorDashboard> createState() => _DonorDashboardState();
}

class _DonorDashboardState extends State<DonorDashboard> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DonorHomeScreen(),
    const DonorRequestsScreen(),
    const DonorVolunteerScreen(),
    const DonorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: DonorBottomNavigation(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          // Refresh donations when profile tab is selected
          if (index == 3) {
            // Profile tab index
            final authState = context.read<AuthBloc>().state;
            if (authState is AuthAuthenticated) {
              context.read<DonationBloc>().add(
                LoadDonorDonationsRequested(donorId: authState.user.id),
              );
            }
          }
        },
      ),
    );
  }
}
