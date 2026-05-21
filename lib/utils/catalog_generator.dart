/// catalog_generator.dart
/// Genera un JSON de prueba en memoria con [count] productos.
/// Simula la carga de un catálogo grande sin necesitar un servidor externo.
String generateCatalogJson(int count) {
  final items = List.generate(
    count,
    (i) => '{"id":$i,"name":"Producto $i","price":${(i * 1.5).toStringAsFixed(2)}}',
  );
  return '[${items.join(',')}]';
}
