import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/portal_theme.dart';
import '../routes/portal_router.dart';
import '../../features/auth/bloc/clerk_auth_bloc.dart';

class PortalScaffold extends StatelessWidget {
  final Widget body;
  final String currentRoute;
  final String title;
  final List<Widget>? actions;

  const PortalScaffold({
    super.key,
    required this.body,
    required this.currentRoute,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;

    return Scaffold(
      backgroundColor: PortalTheme.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: _buildTopGovernmentBar(context, isDesktop),
      ),
      drawer: isDesktop ? null : _buildDrawer(context),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop) _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildStatutoryBanner(context),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopGovernmentBar(BuildContext context, bool isDesktop) {
    return Container(
      decoration: const BoxDecoration(
        color: PortalTheme.primaryGreenDark,
        border: Border(
          bottom: BorderSide(color: PortalTheme.nationalGold, width: 2.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: SafeArea(
        child: Row(
          children: [
            if (!isDesktop)
              Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),

            // Official Emblem Graphic Representation
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [PortalTheme.primaryGreenLight, PortalTheme.primaryGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: PortalTheme.nationalGold, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.account_balance,
                  color: PortalTheme.nationalGold,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Title and Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        'FDRE WOREDA MUNICIPAL TENANCY REGISTRY',
                        style: TextStyle(
                          color: PortalTheme.goldLight,
                          fontSize: isDesktop ? 15 : 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: PortalTheme.primaryGreenLight,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: PortalTheme.nationalGold, width: 0.8),
                        ),
                        child: const Text(
                          'PROC. 1320/2024',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Addis Ababa City Administration • Woreda Registration & Compliance Desk',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: isDesktop ? 12 : 10,
                    ),
                  ),
                ],
              ),
            ),

            if (actions != null) ...actions!,

            const SizedBox(width: 12),

            // Clerk Jurisdiction & Profile Badge
            BlocBuilder<ClerkAuthBloc, ClerkAuthState>(
              builder: (context, state) {
                final clerk = state is ClerkAuthenticated ? state.clerk : null;
                final clerkName = clerk?.fullName ?? 'Abebe Tadesse';
                final jurisdiction = clerk != null
                    ? '${clerk.subCity} • ${clerk.woreda}'
                    : 'Bole Sub-City • Woreda 03';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: PortalTheme.nationalGold,
                        child: Text(
                          clerkName.substring(0, 1),
                          style: const TextStyle(
                            color: PortalTheme.primaryGreenDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (isDesktop) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              clerkName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              jurisdiction,
                              style: TextStyle(
                                color: PortalTheme.goldLight.withOpacity(0.9),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                      ],
                      IconButton(
                        tooltip: 'Sign Out Clerk Session',
                        icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
                        onPressed: () {
                          context.read<ClerkAuthBloc>().add(const ClerkLogoutRequested());
                          Navigator.pushNamedAndRemoveUntil(context, PortalRoutes.login, (r) => false);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatutoryBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      color: PortalTheme.goldContainer,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: Row(
        children: [
          const Icon(Icons.verified_user, color: PortalTheme.goldDark, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'MANDATORY STATUTORY NOTICE: Proclamation No. 1320/2024 Art. 5 mandates all tenancy leases executed within jurisdiction must be sealed and registered within 30 calendar days.',
              style: TextStyle(
                fontSize: 12,
                color: PortalTheme.goldDark,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Addis Ababa Municipal Portal v1.0',
            style: TextStyle(
              fontSize: 11,
              color: PortalTheme.goldDark.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: PortalTheme.surface,
        border: Border(
          right: BorderSide(color: PortalTheme.borderLight, width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildSidebarItem(
            context: context,
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Dashboard Overview',
            route: PortalRoutes.dashboard,
            badgeCount: null,
          ),
          _buildSidebarItem(
            context: context,
            icon: Icons.assignment_outlined,
            activeIcon: Icons.assignment,
            label: 'Contract Registry',
            route: PortalRoutes.registry,
            badgeCount: '38',
            badgeColor: PortalTheme.statusPending,
          ),
          _buildSidebarItem(
            context: context,
            icon: Icons.gavel_outlined,
            activeIcon: Icons.gavel,
            label: 'Proc. 1320/2024 Compliance',
            route: PortalRoutes.compliance,
            badgeCount: '12',
            badgeColor: PortalTheme.statusNearBreach,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Divider(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MUNICIPAL JURISDICTION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: PortalTheme.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          BlocBuilder<ClerkAuthBloc, ClerkAuthState>(
            builder: (context, state) {
              final clerk = state is ClerkAuthenticated ? state.clerk : null;
              final subCity = clerk?.subCity ?? 'Bole';
              final woreda = clerk?.woreda ?? 'Woreda 03';

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PortalTheme.primaryGreenSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PortalTheme.primaryGreen.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_city, size: 16, color: PortalTheme.primaryGreen),
                        const SizedBox(width: 6),
                        Text(
                          '$subCity Sub-City',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: PortalTheme.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$woreda Office • Room 104',
                      style: const TextStyle(
                        fontSize: 12,
                        color: PortalTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: PortalTheme.statusCompliant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Cadastre Link Active',
                          style: TextStyle(
                            fontSize: 11,
                            color: PortalTheme.statusCompliant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Ministry of Urban & Infrastructure\nAddis Ababa Land & Housing Bureau',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: PortalTheme.textMuted.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: _buildSidebar(context),
      ),
    );
  }

  Widget _buildSidebarItem({
    required BuildContext context,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required String route,
    String? badgeCount,
    Color? badgeColor,
  }) {
    final isSelected = currentRoute == route;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: isSelected ? PortalTheme.primaryGreenSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            if (!isSelected) {
              Navigator.pushReplacementNamed(context, route);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? PortalTheme.primaryGreen : PortalTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? PortalTheme.primaryGreenDark : PortalTheme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badgeCount != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor ?? PortalTheme.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeCount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
