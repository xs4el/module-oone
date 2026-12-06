# Notas de Arquitectura y Flujo de Datos

Este documento describe el flujo de datos, la estructura por capas y los puntos de extensión del proyecto para adaptar nuevas entidades y fuentes de datos.

## 1. Capa de Dominio (Entidad)

El modelo principal se encuentra en `lib/features/home/domain/song.dart`. Define la estructura de un elemento individual y su método de mapeo `fromJson`.

Al adaptar una nueva entidad, se renombra la clase mediante refactorización de símbolo (clic derecho -> Rename Symbol) para actualizar todas las referencias e imports de forma segura, y se ajustan los atributos y el constructor.

Casos comunes de mapeo en `fromJson`:

```dart
factory Item.fromJson(Map<String, dynamic> json) {
  // Referencia a un sub-objeto para evitar repetir claves
  final nested = json['nestedObject'] ?? {};
  // Referencia cuando un campo es una lista de valores
  final listField = json['itemsList'] as List?;

  return Item(
    // 1. Campo directo
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    // 2. Campo dentro de un sub-objeto (usando atajo o directo con ?)
    nestedField: nested['field'] ?? '',
    directNested: json['image']?['url'] ?? '',
    // 3. Primer elemento de una lista
    firstElement: (listField != null && listField.isNotEmpty) ? listField[0] : '',
  );
}
```

## 2. Capa de Infraestructura Remota (Servicio HTTP)

El cliente HTTP reside en `lib/features/home/infrastructure/song_api.dart`. Se encarga de consultar el endpoint y transformar la respuesta JSON en una lista tipada.

Variaciones según la estructura raíz del JSON:

- Si la respuesta es un objeto con una clave que contiene la lista (por ejemplo `results`, `items`, `photos`):

```dart
final Map<String, dynamic> decoded = jsonDecode(response.body);
final List<dynamic> list = decoded['results'] ?? [];
return list.map((json) => Item.fromJson(json)).toList();
```

- Si la respuesta es una lista directa que inicia con corchetes:

```dart
final List<dynamic> list = jsonDecode(response.body);
return list.map((json) => Item.fromJson(json)).toList();
```

Si el endpoint requiere un parámetro de búsqueda o filtrado, se recibe como argumento en el método (por ejemplo `searchItems(String query)`) y se interpola en `Uri.parse(...)`.

## 3. Persistencia Local (Base de Datos)

La configuración de SQLite se encuentra en `lib/core/app_database.dart`. Al cambiar de entidad, se actualizan las columnas dentro de la sentencia `CREATE TABLE favorites (...)` en el método `onCreate`, verificando si la clave primaria `id` corresponde a `INTEGER` o `TEXT`.

## 4. DAO de Favoritos

En `lib/features/favorites/infrastructure/favorite_dao.dart` se implementan las operaciones `insertFavorite`, `getFavorites`, `update...` y `deleteFavorite`.

- `insertFavorite` y `getFavorites`: se actualizan el mapa de inserción y el constructor de retorno para coincidir con las columnas definidas en `AppDatabase`.
- `update`: actualiza un campo específico mediante `db.update('favorites', {'campo': valor}, where: 'id = ?', whereArgs: [id])`.
- `deleteFavorite`: elimina registros por `id` mediante `db.delete(...)`.

## 5. Preferencias Locales

Para persistir valores simples (como contadores de resultados o total de elementos guardados), se utiliza `SharedPreferences`:

```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setInt('key', value);
final saved = prefs.getInt('key') ?? 0;
```

## 6. Capa de Presentación, Tema y Recursos

- Vistas: en `lib/features/home/presentation/home_page.dart`, `detail_page.dart` y `lib/features/favorites/presentation/favorites_page.dart` se actualizan los textos e imágenes mostrados en las tarjetas. `FavoritesPage` integra `Dismissible` para eliminación por gesto y `AlertDialog` para edición.
- Flujo de arranque: en `lib/main.dart`, la propiedad `home` define la pantalla inicial (`OnboardingPage`, `LoginPage` o `MainPage`). En `onboarding_page.dart` puede ajustarse la ruta de destino del botón principal.
- Tema: en `lib/main.dart`, `ColorScheme.fromSeed(seedColor: ...)` controla la paleta de colores de toda la aplicación.
- Recursos e íconos: las imágenes se colocan en `assets/images/` y el ícono principal en `assets/icons/icon.png`, regenerando los recursos nativos con `dart run flutter_launcher_icons`.

## 7. Limpieza de Compilación

Antes de empaquetar o distribuir el código fuente, ejecutar `flutter clean` en la raíz del proyecto para eliminar artefactos temporales de compilación.
