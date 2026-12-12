import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/jurisdiction_constants.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/routes/portal_router.dart';
import '../../../../core/widgets/portal_scaffold.dart';
import '../../../../core/models/rental_contract.dart';
import '../bloc/registry_bloc.dart';
import '../widgets/woreda_seal_dialog.dart';
import '../../auth/bloc/clerk_auth_bloc.dart';

class ContractRegistryScreen extends StatefulWidget {
  const ContractRegistryScreen({super.key});

  @override
  State<ContractRegistryScreen> createState() => _ContractRegistryScreenState();
}

class _ContractRegistryScreenState extends State<ContractRegistryScreen> {
  final _searchController = TextEditingController();
  String _selectedSubCity = 'Bole';
  String _selectedWoreda = 'Woreda 03';
  ContractStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    final authState = context.read<ClerkAuthBloc>().state;
    if (authState is ClerkAuthenticated) {
      _selectedSubCity = authState.clerk.subCity;
      _selectedWoreda = authState.clerk.woreda;
    }
    _fetchRegistry();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchRegistry() {
    context.read<RegistryBloc>().add(
      RegistryLoadRequested(
        subCity: _selectedSubCity,
        woreda: _selectedWoreda,
        status: _selectedStatus,
        searchQuery: _searchController.text.trim(),
      ),
    );
  }

  void _onFilterChange() {
    context.read<RegistryBloc>().add(
      RegistryFilterUpdated(
        subCity: _selectedSubCity,
        woreda: _selectedWoreda,
        status: _selectedStatus,
        searchQuery: _searchController.text.trim(),
      ),
    );
  }

  void _openSealDialog(RentalContract contract) {
    final authState = context.read<ClerkAuthBloc>().state;
    final clerkBadge = authState is ClerkAuthenticated ? authState.clerk.badgeId : 'WRD-BOL-2024-001';
    final clerkName = authState is ClerkAuthenticated ? authState.clerk.fullName : 'Abebe Tadesse';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WoredaSealDialog(
        contract: contract,
        clerkBadgeId: clerkBadge,
        clerkName: clerkName,
        onConfirmSeal: (remarks) {
          context.read<RegistryBloc>().add(
            RegistryContractSealed(
              contractId: contract.id,
              clerkBadgeId: clerkBadge,
              clerkName: clerkName,
              remarks: remarks,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      title: 'Jurisdictional Contract Registry',
      currentRoute: PortalRoutes.registry,
      actions: [
        IconButton(
          tooltip: 'Reload Registry Table',
          icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
          onPressed: _fetchRegistry,
        ),
      ],
      body: BlocConsumer<RegistryBloc, RegistryState>(
        listener: (context, state) {
          if (state is RegistryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: PortalTheme.statusBreached),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Filter Controls Toolbar
                _buildFilterBar(),
                const SizedBox(height: 20),

                // Table Card
                if (state is RegistryLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(48.0),
                      child: CircularProgressIndicator(color: PortalTheme.primaryGreen),
                    ),
                  )
                else if (state is RegistryLoaded)
                  _buildTableCard(context, state.contracts)
                else
                  const SizedBox.shrink(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                // Search Input
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by Contract #, Landlord, Tenant, or Parcel ID...',
                      prefixIcon: const Icon(Icons.search, color: PortalTheme.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _onFilterChange();
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => _onFilterChange(),
                  ),
                ),
                const SizedBox(width: 14),

                // Sub-City selector
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedSubCity,
                    decoration: const InputDecoration(
                      labelText: 'Sub-City',
                      prefixIcon: Icon(Icons.location_city, color: PortalTheme.primaryGreen, size: 20),
                    ),
                    items: JurisdictionConstants.subCities.map((city) {
                      return DropdownMenuItem(value: city, child: Text(city, style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (newCity) {
                      if (newCity != null) {
                        setState(() {
                          _selectedSubCity = newCity;
                          _selectedWoreda = JurisdictionConstants.getWoredasForSubCity(newCity).first;
                        });
                        _onFilterChange();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 14),

                // Woreda selector
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedWoreda,
                    decoration: const InputDecoration(
                      labelText: 'Woreda',
                      prefixIcon: Icon(Icons.domain, color: PortalTheme.primaryGreen, size: 20),
                    ),
                    items: JurisdictionConstants.getWoredasForSubCity(_selectedSubCity).map((woreda) {
                      return DropdownMenuItem(value: woreda, child: Text(woreda, style: const TextStyle(fontSize: 13)));
                    }).toList(),
                    onChanged: (newWoreda) {
                      if (newWoreda != null) {
                        setState(() => _selectedWoreda = newWoreda);
                        _onFilterChange();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Status Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Text(
                    'Status Filter: ',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: PortalTheme.textSecondary),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip('All Records', null),
                  _buildFilterChip('Pending Review', ContractStatus.pendingReview),
                  _buildFilterChip('Near-Breach (30-Day)', ContractStatus.nearBreach),
                  _buildFilterChip('Statutory Breached', ContractStatus.breached),
                  _buildFilterChip('Registered & Sealed', ContractStatus.registered),
                  _buildFilterChip('Rent Cap Violation', ContractStatus.flaggedForRentCap),
                  _buildFilterChip('Disputed / Encumbered', ContractStatus.disputed),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, ContractStatus? status) {
    final isSelected = _selectedStatus == status;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        selected: isSelected,
        selectedColor: PortalTheme.primaryGreenSurface,
        checkmarkColor: PortalTheme.primaryGreen,
        labelStyle: TextStyle(color: isSelected ? PortalTheme.primaryGreenDark : PortalTheme.textPrimary),
        backgroundColor: Colors.white,
        side: BorderSide(
          color: isSelected ? PortalTheme.primaryGreen : PortalTheme.borderLight,
        ),
        onSelected: (_) {
          setState(() => _selectedStatus = status);
          _onFilterChange();
        },
      ),
    );
  }

  Widget _buildTableCard(BuildContext context, List<RentalContract> contracts) {
    final currencyFormatter = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jurisdictional Tenancy Roll (${contracts.length} Records)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: PortalTheme.primaryGreenDark,
                  ),
                ),
                Text(
                  'Scope: $_selectedSubCity • $_selectedWoreda',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: PortalTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (contracts.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                child: const Column(
                  children: [
                    Icon(Icons.search_off, size: 48, color: PortalTheme.textMuted),
                    SizedBox(height: 12),
                    Text(
                      'No contracts match the selected filters within this Woreda jurisdiction.',
                      style: TextStyle(color: PortalTheme.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('CONTRACT #')),
                    DataColumn(label: Text('EXECUTION DATE')),
                    DataColumn(label: Text('LANDLORD (FAYDA FIN)')),
                    DataColumn(label: Text('TENANT (FAYDA FIN)')),
                    DataColumn(label: Text('PARCEL & PROPERTY')),
                    DataColumn(label: Text('MONTHLY RENT')),
                    DataColumn(label: Text('STATUTORY 30-DAY WINDOW')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('REGISTRATION ACTIONS')),
                  ],
                  rows: contracts.map((c) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(c.contractNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                        DataCell(
                          Text(DateFormat('dd MMM yyyy').format(c.executionDate), style: const TextStyle(fontSize: 12.5)),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(c.landlordName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text(c.landlordFaydaId, style: const TextStyle(fontSize: 11, color: PortalTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(c.tenantName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text(c.tenantFaydaId, style: const TextStyle(fontSize: 11, color: PortalTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${c.subCity}, ${c.woreda}', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                              Text('Parcel: ${c.parcelId} (${c.contractAreaSqm.toStringAsFixed(0)} m²)',
                                  style: const TextStyle(fontSize: 11, color: PortalTheme.textMuted)),
                            ],
                          ),
                        ),
                        DataCell(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(currencyFormatter.format(c.monthlyRentETB),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              if (c.previousRentETB != null)
                                Text(
                                  '+${c.rentIncreasePercentage.toStringAsFixed(1)}% vs Prior',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: c.isRentCapViolated ? PortalTheme.statusBreached : PortalTheme.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        DataCell(_buildStatutoryPill(c)),
                        DataCell(_buildStatusBadge(c.status)),
                        DataCell(
                          Row(
                            children: [
                              // Compare Deed Carta
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                ),
                                icon: const Icon(Icons.compare_arrows, size: 16),
                                label: const Text('Review Carta', style: TextStyle(fontSize: 12)),
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    PortalRoutes.contractReview,
                                    arguments: c.id,
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              // Fast Seal action if pending or near breach
                              if (c.status != ContractStatus.registered)
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: PortalTheme.primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.verified, size: 16),
                                  label: const Text('Seal', style: TextStyle(fontSize: 12)),
                                  onPressed: () => _openSealDialog(c),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: PortalTheme.primaryGreenSurface,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.check_circle, size: 14, color: PortalTheme.statusCompliant),
                                      SizedBox(width: 4),
                                      Text(
                                        'Sealed',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: PortalTheme.statusCompliant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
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

  Widget _buildStatutoryPill(RentalContract c) {
    if (c.status == ContractStatus.registered) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PortalTheme.statusCompliantBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text('Compliant', style: TextStyle(color: PortalTheme.statusCompliant, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    }

    final days = c.daysSinceExecution;
    final remaining = c.daysRemainingUntilDeadline;

    if (c.isBreached) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PortalTheme.statusBreachedBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('Breached ($days d)', style: const TextStyle(color: PortalTheme.statusBreached, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    }

    if (c.isNearBreach) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PortalTheme.statusNearBreachBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('Urgent ($remaining d left)', style: const TextStyle(color: PortalTheme.statusNearBreach, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: PortalTheme.statusPendingBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('Day $days / 30', style: const TextStyle(color: PortalTheme.statusPending, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStatusBadge(ContractStatus status) {
    Color fg;
    switch (status) {
      case ContractStatus.registered:
        fg = PortalTheme.statusCompliant;
        break;
      case ContractStatus.nearBreach:
        fg = PortalTheme.statusNearBreach;
        break;
      case ContractStatus.breached:
      case ContractStatus.flaggedForRentCap:
        fg = PortalTheme.statusBreached;
        break;
      case ContractStatus.disputed:
        fg = PortalTheme.statusDisputed;
        break;
      case ContractStatus.pendingReview:
      default:
        fg = PortalTheme.statusPending;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
