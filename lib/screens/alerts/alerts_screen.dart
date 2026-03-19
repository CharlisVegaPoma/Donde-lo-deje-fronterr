// lib/screens/alerts/alerts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/medicines_service.dart';
import '../../models/medicine_model.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String? _filterStatus;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<MedicinesService>(context, listen: false).fetchMedicines();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicinesService>(
      builder: (context, medService, _) {
        if (medService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final expired = medService.expiredMedicines;
        final expiring = medService.expiringMedicines;
        final all = medService.medicines;
        final valid = all
            .where((m) => m.expirationStatus == 'Vigente')
            .toList();
        final upcoming = all
            .where((m) => m.expirationStatus == 'Próxima')
            .toList();

        if (all.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 80,
                  color: Colors.green[400],
                ),
                const SizedBox(height: 16),
                Text(
                  '¡Todo en orden!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'No hay medicinas vencidas ni por vencer',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: DropdownButtonFormField<String>(
                initialValue: _filterStatus,
                decoration: InputDecoration(
                  labelText: 'Filtrar por estado',
                  prefixIcon: const Icon(Icons.filter_list),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 12,
                  ),
                ),
                isExpanded: true,
                items: const [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text('Todos los estados'),
                  ),
                  DropdownMenuItem(
                    value: 'Vigente',
                    child: Text('🟢 Vigentes'),
                  ),
                  DropdownMenuItem(
                    value: 'Próxima',
                    child: Text('🟡 Próximas'),
                  ),
                  DropdownMenuItem(
                    value: 'Por vencer',
                    child: Text('🟠 Por vencer'),
                  ),
                  DropdownMenuItem(
                    value: 'Vencida',
                    child: Text('🔴 Vencidas'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _filterStatus = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => medService.fetchMedicines(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_filterStatus == null || _filterStatus == 'Vencida')
                      if (expired.isNotEmpty) ...[
                        _SectionHeader(
                          title: '⚠️ Medicinas Vencidas',
                          count: expired.length,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 8),
                        ...expired.map(
                          (med) => _AlertCard(medicine: med, color: Colors.red),
                        ),
                        const SizedBox(height: 24),
                      ],
                    if (_filterStatus == null || _filterStatus == 'Por vencer')
                      if (expiring.isNotEmpty) ...[
                        _SectionHeader(
                          title: '🔔 Por Vencer (7 días)',
                          count: expiring.length,
                          color: Colors.orange,
                        ),
                        const SizedBox(height: 8),
                        ...expiring.map(
                          (med) =>
                              _AlertCard(medicine: med, color: Colors.orange),
                        ),
                        const SizedBox(height: 24),
                      ],
                    if (_filterStatus == null || _filterStatus == 'Próxima')
                      if (upcoming.isNotEmpty) ...[
                        _SectionHeader(
                          title: '🟡 Próximas a vencer',
                          count: upcoming.length,
                          color: Colors.amber,
                        ),
                        const SizedBox(height: 8),
                        ...upcoming.map(
                          (med) =>
                              _AlertCard(medicine: med, color: Colors.amber),
                        ),
                        const SizedBox(height: 24),
                      ],
                    if (_filterStatus == null || _filterStatus == 'Vigente')
                      if (valid.isNotEmpty) ...[
                        _SectionHeader(
                          title: '🟢 Vigentes',
                          count: valid.length,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 8),
                        ...valid.map(
                          (med) =>
                              _AlertCard(medicine: med, color: Colors.green),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Encabezado de sección ──
class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tarjeta de alerta ──
class _AlertCard extends StatelessWidget {
  final MedicineModel medicine;
  final Color color;

  const _AlertCard({required this.medicine, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(Icons.medication, color: color),
        ),
        title: Text(
          medicine.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (medicine.dosage != null)
              Text('${medicine.dosageForm} - ${medicine.dosage}'),
            Text(
              medicine.daysUntilExpiration != null &&
                      medicine.daysUntilExpiration! < 0
                  ? 'Venció hace ${medicine.daysUntilExpiration!.abs()} días'
                  : 'Vence en ${medicine.daysUntilExpiration ?? "?"} días',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        trailing: Text(
          'Cant: ${medicine.quantity}',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }
}
