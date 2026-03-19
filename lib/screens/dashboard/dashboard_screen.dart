// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:inventory_app/screens/home_screen.dart';
import 'package:provider/provider.dart';
import '../../services/items_service.dart';
import '../../services/medicines_service.dart';
import '../../services/notification_service.dart';
// imports de los widgets
import '../../widgets/stat_card.dart';
import '../../widgets/alert_section.dart';
import '../../widgets/mini_stat.dart';
import '../../widgets/category_progress.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<ItemsService>(context, listen: false).fetchItems();
        Provider.of<MedicinesService>(context, listen: false).fetchMedicines();
      }
    });
  }

  void _navigateToTab(int index) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    homeState?.changeTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<ItemsService, MedicinesService>(
        builder: (context, itemsService, medService, _) {
          if (itemsService.isLoading || medService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = itemsService.items;
          final medicines = medService.medicines;

          // Estadísticas de items
          final totalItems = items.length;
          final totalQuantity = items.fold<int>(
            0,
            (sum, item) => sum + item.quantity,
          );
          final totalValue = items.fold<double>(
            0,
            (sum, item) => sum + (item.purchasePrice ?? 0) * item.quantity,
          );

          final itemsWithPhoto = items.where((i) => i.photos.isNotEmpty).length;

          // Categorías de items (conteo)
          final categoryCount = <String, int>{};
          for (final item in items) {
            final cat = item.categoryName ?? 'Sin categorías';
            categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
          }

          // Estadísticas de medicinas
          final totalMedicines = medicines.length;
          final expired = medicines
              .where((m) => m.expirationStatus == 'Vencida')
              .toList();
          final aboutToExpire = medicines
              .where((m) => m.expirationStatus == 'Por vencer')
              .toList();
          final upcoming = medicines
              .where((m) => m.expirationStatus == 'Próxima')
              .toList();
          final valid = medicines
              .where((m) => m.expirationStatus == 'Vigente')
              .toList();

          return RefreshIndicator(
            onRefresh: () async {
              await itemsService.fetchItems();
              await medService.fetchMedicines();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Resumen general ──
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            splashColor: Colors.blue.withValues(alpha: 0.13),
                            overlayColor: WidgetStateProperty.all(
                              Colors.blue.withValues(alpha: 0.08),
                            ),
                            highlightColor: Colors.blue.withValues(alpha: 0.1),
                            onTap: () => _navigateToTab(1),

                            child: StatCard(
                              icon: Icons.inventory_2,
                              color: Colors.blue,
                              title: 'Objetos',
                              value: '$totalItems',
                              subtitle: '$totalQuantity unidades',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            splashColor: Colors.teal.withValues(alpha: 0.13),
                            highlightColor: Colors.teal.withValues(alpha: 0.1),
                            onTap: () => _navigateToTab(2),
                            child: StatCard(
                              icon: Icons.medication,
                              color: Colors.teal,
                              title: 'Medicinas',
                              value: '$totalMedicines',
                              subtitle: '${valid.length} vigentes',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          icon: Icons.attach_money,
                          color: Colors.green,
                          title: 'Valor total',
                          value: 'S/ ${totalValue.toStringAsFixed(2)}',
                          subtitle: 'del inventario',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          icon: Icons.camera_alt,
                          color: Colors.purple,
                          title: 'Con foto',
                          value: '$itemsWithPhoto',
                          subtitle: 'de $totalItems objetos',
                        ),
                      ),
                    ],
                  ),

                  // ── Alertas de medicinas ──
                  if (expired.isNotEmpty || aboutToExpire.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      '⚠️ Alertas de medicinas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (expired.isNotEmpty)
                      AlertSection(
                        title: '🔴 Vencidas (${expired.length})',
                        color: Colors.red,
                        medicines: expired
                            .map(
                              (m) =>
                                  '${m.name} - venció hace ${m.daysUntilExpiration!.abs()} días',
                            )
                            .toList(),
                      ),
                    if (aboutToExpire.isNotEmpty)
                      AlertSection(
                        title: '🟠 Por vencer (${aboutToExpire.length})',
                        color: Colors.orange,
                        medicines: aboutToExpire
                            .map(
                              (m) =>
                                  '${m.name} - vence en ${m.daysUntilExpiration} días',
                            )
                            .toList(),
                      ),
                    if (upcoming.isNotEmpty)
                      AlertSection(
                        title: '🟡 Próximas (${upcoming.length})',
                        color: Colors.amber,
                        medicines: upcoming
                            .map(
                              (m) =>
                                  '${m.name} - vence en ${m.daysUntilExpiration} días',
                            )
                            .toList(),
                      ),
                  ],

                  // ── Objetos por categoría ──
                  if (categoryCount.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    CategoryProgress(
                      categoryCount: categoryCount,
                      totalItems: totalItems,
                    ),
                  ],

                  // ── Estado de medicinas (gráfico) ──
                  if (totalMedicines > 0) ...[
                    const SizedBox(height: 24),
                    const Text(
                      '💊 Estado de medicinas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        MiniStat(
                          label: 'Vigentes',
                          count: valid.length,
                          color: Colors.green,
                        ),
                        MiniStat(
                          label: 'Próximas',
                          count: upcoming.length,
                          color: Colors.amber,
                        ),
                        MiniStat(
                          label: 'Por vencer',
                          count: aboutToExpire.length,
                          color: Colors.orange,
                        ),
                        MiniStat(
                          label: 'Vencidas',
                          count: expired.length,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ],

                  // Si no hay datos
                  if (totalItems == 0 && totalMedicines == 0) ...[
                    const SizedBox(height: 60),
                    Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.dashboard_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tu dashboard está vacío',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Agrega objetos y medicinas para ver las estadísticas',
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Botón de prueba de notificaciones
                  OutlinedButton.icon(
                    onPressed: () async {
                      await NotificationService().showTestNotification();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notificación de prueba enviada'),
                            backgroundColor: Colors.blue,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Probar notificaciones'),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Tarjeta de estadística ──


// ── Sección de alertas ──


// ── Mini estadística para estado de medicinas ──
