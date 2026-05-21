import 'dart:convert';
import 'dart:developer' as dev;

import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../utils/catalog_generator.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Top-level function requerida por compute()
// NO puede ser un método de clase ni una función anónima porque compute()
// la ejecuta en un Isolate separado con su propio heap de memoria.
// ─────────────────────────────────────────────────────────────────────────────
List<Product> _parseProducts(String jsonString) {
  final List<dynamic> raw = jsonDecode(jsonString) as List;
  return raw.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
}

/// CatalogScreen — pantalla principal del laboratorio.
///
/// Expone dos modos de carga accesibles desde el menú:
/// 1. **Bloqueante** (`_loadCatalogBlocking`): parsea el JSON en el main thread
///    con trazas `dart:developer` para identificar el cuello de botella en
///    Flutter DevTools > Performance > Timeline.
/// 2. **Optimizado** (`_loadCatalogOptimized`): migra el parse a un Isolate
///    secundario con `compute()`, manteniendo el UI thread libre.
/// 3. **Con Firebase Tracing** (`_loadCatalogWithTracing`): versión optimizada
///    que además registra la traza `catalog_load` en Firebase Performance
///    con la métrica custom `product_count`.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<Product> _products = [];
  bool _loading = false;
  String _mode = 'Sin cargar';
  String _lastDuration = '';

  // ─── VERSIÓN BLOQUEANTE (Baseline para DevTools) ───────────────────────────
  /// ❌ jsonDecode en el main thread provoca jank.
  /// El CircularProgressIndicator se congela porque el UI thread está ocupado.
  /// Usar en modo profile para capturar frames rojos en DevTools Timeline.
  Future<void> _loadCatalogBlocking() async {
    setState(() {
      _loading = true;
      _mode = '❌ Bloqueante (main thread)';
    });

    final stopwatch = Stopwatch()..start();

    dev.Timeline.startSync('generateJson');
    final jsonString = generateCatalogJson(1000);
    dev.Timeline.finishSync();

    dev.Timeline.startSync('jsonDecode');
    final List<dynamic> raw = jsonDecode(jsonString) as List;
    dev.Timeline.finishSync();

    dev.Timeline.startSync('mapToProducts');
    final products = raw.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    dev.Timeline.finishSync();

    stopwatch.stop();

    setState(() {
      _products = products;
      _loading = false;
      _lastDuration = '${stopwatch.elapsedMilliseconds} ms (main thread)';
    });
  }

  // ─── VERSIÓN OPTIMIZADA CON compute() ─────────────────────────────────────
  /// ✅ compute() ejecuta _parseProducts en un Isolate separado.
  /// El UI thread permanece libre → el CircularProgressIndicator gira sin jank.
  /// Los frames en DevTools Timeline se mantienen verdes (< 16ms).
  Future<void> _loadCatalogOptimized() async {
    setState(() {
      _loading = true;
      _mode = '✅ Optimizado (compute/Isolate)';
    });

    final stopwatch = Stopwatch()..start();
    final jsonString = generateCatalogJson(1000);

    // compute() serializa los argumentos, crea un Isolate, ejecuta la función
    // y devuelve el resultado de vuelta al main thread.
    final products = await compute(_parseProducts, jsonString);

    stopwatch.stop();

    setState(() {
      _products = products;
      _loading = false;
      _lastDuration = '${stopwatch.elapsedMilliseconds} ms (isolate)';
    });
  }

  // ─── VERSIÓN CON FIREBASE PERFORMANCE MONITORING ──────────────────────────
  /// ✅ Versión optimizada + trazas personalizadas en Firebase Performance.
  /// La traza `catalog_load` aparece en Firebase Console > Performance >
  /// Custom Traces con la métrica `product_count`.
  Future<void> _loadCatalogWithTracing() async {
    setState(() {
      _loading = true;
      _mode = '🔥 Firebase Performance Tracing';
    });

    // Inicia la traza personalizada en Firebase Performance
    final trace = FirebasePerformance.instance.newTrace('catalog_load');
    await trace.start();

    final stopwatch = Stopwatch()..start();
    final jsonString = generateCatalogJson(1000);
    final products = await compute(_parseProducts, jsonString);
    stopwatch.stop();

    // Agrega métrica custom: número de productos parseados
    // setMetric registra métricas int (putMetric fue renombrado en firebase_performance 0.10.x)
    trace.setMetric('product_count', products.length);
    await trace.stop(); // Registra duración y métricas en Firebase

    setState(() {
      _products = products;
      _loading = false;
      _lastDuration = '${stopwatch.elapsedMilliseconds} ms (isolate + Firebase)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: const Text(
          'Catálogo de Productos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Acerca del laboratorio',
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Banner de estado ──────────────────────────────────────────────
          _StatusBanner(
            mode: _mode,
            duration: _lastDuration,
            productCount: _products.length,
          ),

          // ── Lista de productos ────────────────────────────────────────────
          Expanded(
            child: _loading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: colorScheme.primary),
                        const SizedBox(height: 16),
                        Text(
                          'Cargando catálogo…',
                          style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  )
                : _products.isEmpty
                    ? _EmptyState(onLoad: _loadCatalogWithTracing)
                    : ListView.builder(
                        itemCount: _products.length,
                        itemBuilder: (ctx, i) {
                          final p = _products[i];
                          return _ProductTile(product: p);
                        },
                      ),
          ),
        ],
      ),

      // ── FAB con menú de carga ─────────────────────────────────────────────
      floatingActionButton: _LoadMenu(
        onBlocking: _loadCatalogBlocking,
        onOptimized: _loadCatalogOptimized,
        onFirebase: _loadCatalogWithTracing,
        loading: _loading,
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Post-Contenido 2'),
        content: const Text(
          'Este laboratorio demuestra:\n\n'
          '❌ Carga bloqueante en main thread\n'
          '   → genera jank visible en DevTools\n\n'
          '✅ Migración con compute()\n'
          '   → Isolate secundario, sin jank\n\n'
          '🔥 Firebase Performance Monitoring\n'
          '   → traza personalizada catalog_load',
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets auxiliares
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final String mode;
  final String duration;
  final int productCount;

  const _StatusBanner({
    required this.mode,
    required this.duration,
    required this.productCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: colorScheme.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mode,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
              fontSize: 13,
            ),
          ),
          if (duration.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Tiempo: $duration  •  Productos: $productCount',
              style: TextStyle(
                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: colorScheme.surfaceContainerHighest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primary.withValues(alpha: 0.15),
          child: Text(
            '#${product.id}',
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onLoad;
  const _EmptyState({required this.onLoad});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 72, color: colorScheme.primary.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'Catálogo vacío',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Presiona el botón ➕ para cargar productos',
            style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onLoad,
            icon: const Icon(Icons.download_rounded),
            label: const Text('Cargar con Firebase Tracing'),
          ),
        ],
      ),
    );
  }
}

class _LoadMenu extends StatelessWidget {
  final VoidCallback onBlocking;
  final VoidCallback onOptimized;
  final VoidCallback onFirebase;
  final bool loading;

  const _LoadMenu({
    required this.onBlocking,
    required this.onOptimized,
    required this.onFirebase,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const FloatingActionButton(
        onPressed: null,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _FabOption(
          label: '🔥 Firebase Tracing',
          icon: Icons.local_fire_department,
          color: Colors.deepOrange,
          onPressed: onFirebase,
        ),
        const SizedBox(height: 8),
        _FabOption(
          label: '✅ Optimizado (Isolate)',
          icon: Icons.bolt,
          color: Colors.green,
          onPressed: onOptimized,
        ),
        const SizedBox(height: 8),
        _FabOption(
          label: '❌ Bloqueante (baseline)',
          icon: Icons.warning_amber,
          color: Colors.red,
          onPressed: onBlocking,
        ),
      ],
    );
  }
}

class _FabOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _FabOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ),
        const SizedBox(width: 8),
        FloatingActionButton.small(
          heroTag: label,
          backgroundColor: color,
          onPressed: onPressed,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    );
  }
}
