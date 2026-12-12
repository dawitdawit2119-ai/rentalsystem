import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/jurisdiction_constants.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/routes/portal_router.dart';
import '../../../../core/widgets/portal_scaffold.dart';
import '../../../../core/models/rental_contract.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/metric_card.dart';
import '../../auth/bloc/clerk_auth_bloc.dart';

class DashboardOverviewScreen extends StatefulWidget {
  const DashboardOverviewScreen({super.key});

  @override
  State<DashboardOverviewScreen> createState() => _DashboardOverviewScreenState();
}

class _DashboardOverviewScreenState extends State<DashboardOverviewScreen> {
  String _selectedSubCity = 'Bole';
  String _selectedWoreda = 'Woreda 03';

  @override
  void initState() {
    super.initState();
    final authState = context.read<ClerkAuthBloc>().state;
    if (authState is ClerkAuthenticated) {
      _selectedSubCity = authState.clerk.subCity;
      _selectedWoreda = authState.clerk.woreda;
    }
    _loadData();
  }

  void _loadData() {
    context.read<DashboardBloc>().add(
      DashboardLoadRequested(
        subCity: _selectedSubCity,
        woreda: _selectedWoreda,
      ),
    );
  }

  void _onJurisdictionFilterChanged(String? newSubCity, String? newWoreda) {
    setState(() {
      if (newSubCity != null) {
        _selectedSubCity = newSubCity;
        final woredas = JurisdictionConstants.getWoredasForSubCity(newSubCity);
        if (!woredas.contains(_selectedWoreda)) {
          _selectedWoreda = woredas.first;
        }
      }
      if (newWoreda != null) {
        _selectedWoreda = newWoreda;
      }
    });

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      title: 'Dashboard Overview',
      currentRoute: PortalRoutes.dashboard,
      actions: [
        IconButton(
          tooltip: 'Refresh Registry Metrics',
          icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
          onPressed: () {
            context.read<DashboardBloc>().add(
              DashboardRefreshRequested(
                subCity: _selectedSubCity,
                woreda: _selectedWoreda,
              ),
            );
          },
        ),
      ],
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: PortalTheme.primaryGreen),
                  SizedBox(height: 16),
                  Text(
                    'Loading Woreda Tenancy Records & Compliance Data...',
                    style: TextStyle(color: PortalTheme.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: PortalTheme.statusBreached),
                  const SizedBox(height: 16),
                  Text('Failed to load dashboard: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is DashboardLoaded) {
            final metrics = state.metrics;
            final urgentContracts = state.urgentNearBreachContracts;
            final recent = state.recentContracts;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Jurisdiction Header & Filter
                  _buildJurisdictionToolbar(context),
                  const SizedBox(height: 20),

                  // Urgent Statutory Warning Banner (if any leases approaching 30-day statutory deadline)
                  if (urgentContracts.isNotEmpty) ...[
                    _buildUrgentStatutoryAlert(urgentContracts),
                    const SizedBox(height: 24),
                  ],

                  // 4 Primary Metric Cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final int crossAxisCount = width > 1100 ? 4 : (width > 650 ? 2 : 1);

                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: width > 1100 ? 1.45 : 1.35,
                        children: [
                          MetricCard(
                            title: 'Registered Leases',
                            value: NumberFormat('#,###').format(metrics.totalRegisteredLeases),
                            subtitle: 'Formally sealed & registered under Proclamation No. 1320/2024',
                            icon: Icons.verified,
                            accentColor: PortalTheme.statusCompliant,
                            backgroundColor: PortalTheme.statusCompliantBg,
                            badgeText: '${metrics.complianceRatePercentage}% Compliant',
                            badgeColor: PortalTheme.statusCompliant,
                            onTap: () {
                              Navigator.pushNamed(context, PortalRoutes.registry);
                            },
                          ),
                          MetricCard(
                            title: 'Pending Registration',
                            value: '${metrics.pendingRegistration}',
                            subtitle: 'Awaiting clerk Title Carta verification and official digital seal',
                            icon: Icons.pending_actions,
                            accentColor: PortalTheme.statusPending,
                            backgroundColor: PortalTheme.statusPendingBg,
                            badgeText: 'Review Queue',
                            badgeColor: PortalTheme.statusPending,
                            onTap: () {
                              Navigator.pushNamed(context, PortalRoutes.registry);
                            },
                          ),
                          MetricCard(
                            title: 'Near-Breach (30-Day Window)',
                            value: '${metrics.nearBreachApproachingDeadline}',
                            subtitle: 'Contracts between Day 21 and 29 without municipal registration seal',
                            icon: Icons.hourglass_top,
                            accentColor: PortalTheme.statusNearBreach,
                            backgroundColor: PortalTheme.statusNearBreachBg,
                            badgeText: 'Statutory Urgency',
                            badgeColor: PortalTheme.statusNearBreach,
                            onTap: () {
                              Navigator.pushNamed(context, PortalRoutes.compliance);
                            },
                          ),
                          MetricCard(
                            title: 'Disputed or Encumbered',
                            value: '${metrics.disputedOrEncumberedLeases}',
                            subtitle: 'Bank mortgage liens or disputed ownership blocks requiring hearing',
                            icon: Icons.report_problem,
                            accentColor: PortalTheme.statusDisputed,
                            backgroundColor: PortalTheme.statusDisputedBg,
                            badgeText: 'Escalated',
                            badgeColor: PortalTheme.statusDisputed,
                            onTap: () {
                              Navigator.pushNamed(context, PortalRoutes.registry);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Proclamation 1320/2024 Legal Compliance Rate Bar & Financial Summary
                  _buildComplianceAnalyticsCard(metrics),
                  const SizedBox(height: 24),

                  // Recent Jurisdictional Submissions Table
                  _buildRecentSubmissionsCard(context, recent),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildJurisdictionToolbar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PortalTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: PortalTheme.primaryGreenSurface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.pin_drop, color: PortalTheme.primaryGreen, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jurisdictional Tenancy Filter',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: PortalTheme.primaryGreenDark,
                  ),
                ),
                Text(
                  'Scope metrics and lease records by municipal Sub-City and Woreda',
                  style: TextStyle(
                    fontSize: 12,
                    color: PortalTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          // Sub City Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: PortalTheme.surfaceSecondary,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: PortalTheme.borderLight),
            ),
            child: DropdownButton<String>(
              value: _selectedSubCity,
              underline: const SizedBox.shrink(),
              items: JurisdictionConstants.subCities.map((city) {
                return DropdownMenuItem(value: city, child: Text(city, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) => _onJurisdictionFilterChanged(val, null),
            ),
          ),
          const SizedBox(width: 10),
          // Woreda Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: PortalTheme.surfaceSecondary,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: PortalTheme.borderLight),
            ),
            child: DropdownButton<String>(
              value: _selectedWoreda,
              underline: const SizedBox.shrink(),
              items: JurisdictionConstants.getWoredasForSubCity(_selectedSubCity).map((woreda) {
                return DropdownMenuItem(value: woreda, child: Text(woreda, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) => _onJurisdictionFilterChanged(null, val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgentStatutoryAlert(List<RentalContract> urgent) {
    final highestUrgency = urgent.first;
    final daysRemaining = highestUrgency.daysRemainingUntilDeadline;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PortalTheme.statusNearBreachBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PortalTheme.statusNearBreach, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: PortalTheme.statusNearBreach,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'STATUTORY DEADLINE ACTION REQUIRED: ',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: PortalTheme.statusNearBreach,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      '${urgent.length} Contracts Approaching Day 30',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: PortalTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Contract ${highestUrgency.contractNumber} (${highestUrgency.propertyAddress}) executed ${highestUrgency.daysSinceExecution} days ago. Only $daysRemaining calendar days remain to register and seal before statutory penalties trigger under Proclamation No. 1320/2024.',
                  style: const TextStyle(fontSize: 12.5, color: PortalTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: PortalTheme.statusNearBreach,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.assignment_turned_in, size: 18),
            label: const Text('Review Urgently'),
            onPressed: () {
              Navigator.pushNamed(
                context,
                PortalRoutes.contractReview,
                arguments: highestUrgency.id,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceAnalyticsCard(dynamic metrics) {
    final currencyFormatter = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Proclamation No. 1320/2024 Statutory Compliance Health',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: PortalTheme.primaryGreenDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '30-Day Registration Window Enforcement & Rent Ceiling Audits',
                      style: TextStyle(fontSize: 12, color: PortalTheme.textMuted),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: PortalTheme.primaryGreenSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PortalTheme.primaryGreenLight),
                  ),
                  child: Text(
                    'Overall Municipal Score: ${metrics.complianceRatePercentage}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: PortalTheme.primaryGreenDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (metrics.complianceRatePercentage / 100.0).clamp(0.0, 1.0),
                backgroundColor: PortalTheme.borderLight,
                valueColor: const AlwaysStoppedAnimation<Color>(PortalTheme.statusCompliant),
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildComplianceSubStat(
                    label: 'Monitored Monthly Escrow Volume',
                    value: currencyFormatter.format(metrics.totalMonthlyEscrowVolumeETB),
                    color: PortalTheme.primaryGreen,
                    icon: Icons.payments_outlined,
                  ),
                ),
                const VerticalDivider(width: 32),
                Expanded(
                  child: _buildComplianceSubStat(
                    label: 'Rent Cap Violations Flagged (>10%)',
                    value: '${metrics.rentCapViolationsFlagged} Cases',
                    color: PortalTheme.statusBreached,
                    icon: Icons.trending_up,
                  ),
                ),
                const VerticalDivider(width: 32),
                Expanded(
                  child: _buildComplianceSubStat(
                    label: 'Statutory 30-Day Breaches',
                    value: '${metrics.statutoryBreachedLeases} Overdue',
                    color: PortalTheme.statusBreached,
                    icon: Icons.gavel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplianceSubStat({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5, color: PortalTheme.textMuted)),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentSubmissionsCard(BuildContext context, List<RentalContract> recent) {
    final currencyFormatter = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);
    final dateFormatter = DateFormat('MMM dd, yyyy');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Leases In Jurisdiction Queue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: PortalTheme.primaryGreenDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Contracts requiring Title Deed Carta cross-check and official digital seal',
                      style: TextStyle(fontSize: 12, color: PortalTheme.textMuted),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.table_rows, size: 16),
                  label: const Text('View All in Registry'),
                  onPressed: () {
                    Navigator.pushNamed(context, PortalRoutes.registry);
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('CONTRACT #')),
                  DataColumn(label: Text('LANDLORD / TENANT')),
                  DataColumn(label: Text('PROPERTY & PARCEL')),
                  DataColumn(label: Text('MONTHLY RENT')),
                  DataColumn(label: Text('30-DAY WINDOW')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('ACTION')),
                ],
                rows: recent.map((contract) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          contract.contractNumber,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              contract.landlordName,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            Text(
                              'Tenant: ${contract.tenantName}',
                              style: const TextStyle(fontSize: 11, color: PortalTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${contract.subCity}, ${contract.woreda}',
                              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                            ),
                            Text(
                              'Parcel: ${contract.parcelId}',
                              style: const TextStyle(fontSize: 11, color: PortalTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          currencyFormatter.format(contract.monthlyRentETB),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ),
                      DataCell(_buildStatutoryWindowPill(contract)),
                      DataCell(_buildStatusBadge(contract.status)),
                      DataCell(
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: contract.status == ContractStatus.registered
                                ? PortalTheme.surfaceSecondary
                                : PortalTheme.primaryGreen,
                            foregroundColor: contract.status == ContractStatus.registered
                                ? PortalTheme.primaryGreen
                                : Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            side: contract.status == ContractStatus.registered
                                ? const BorderSide(color: PortalTheme.primaryGreen)
                                : null,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              PortalRoutes.contractReview,
                              arguments: contract.id,
                            );
                          },
                          child: Text(
                            contract.status == ContractStatus.registered ? 'View Seal' : 'Review & Seal',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatutoryWindowPill(RentalContract c) {
    if (c.status == ContractStatus.registered) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PortalTheme.statusCompliantBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'Sealed & Compliant',
          style: TextStyle(
            color: PortalTheme.statusCompliant,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final days = c.daysSinceExecution;
    final remaining = c.daysRemainingUntilDeadline;

    Color bg;
    Color text;
    String label;

    if (c.isBreached) {
      bg = PortalTheme.statusBreachedBg;
      text = PortalTheme.statusBreached;
      label = 'Breached: $days Days';
    } else if (c.isNearBreach) {
      bg = PortalTheme.statusNearBreachBg;
      text = PortalTheme.statusNearBreach;
      label = 'Day $days / 30 ($remaining left)';
    } else {
      bg = PortalTheme.statusPendingBg;
      text = PortalTheme.statusPending;
      label = 'Day $days / 30';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusBadge(ContractStatus status) {
    Color bg;
    Color fg;
    String text = status.displayName;

    switch (status) {
      case ContractStatus.registered:
        bg = PortalTheme.statusCompliantBg;
        fg = PortalTheme.statusCompliant;
        break;
      case ContractStatus.nearBreach:
        bg = PortalTheme.statusNearBreachBg;
        fg = PortalTheme.statusNearBreach;
        break;
      case ContractStatus.breached:
      case ContractStatus.flaggedForRentCap:
        bg = PortalTheme.statusBreachedBg;
        fg = PortalTheme.statusBreached;
        break;
      case ContractStatus.disputed:
        bg = PortalTheme.statusDisputedBg;
        fg = PortalTheme.statusDisputed;
        break;
      case ContractStatus.pendingReview:
      default:
        bg = PortalTheme.statusPendingBg;
        fg = PortalTheme.statusPending;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

extension RentalContractAddress on RentalContract {
  String get propertyAddress => '$subCity, $woreda, Kebele $kebele, H# $houseNumber';
}
