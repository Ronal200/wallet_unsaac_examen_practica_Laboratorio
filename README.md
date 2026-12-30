# Wallet UNSAAC — Release candidate 2.0 (EPL-UII)

Aplicación Flutter de finanzas personales. Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II.
Autor de la entrega: Choquenaira Garcia Ronal Franklin (174941).

- Versión `2.0.0+2`, Android (`pe.edu.unsaac.wallet_unsaac`), etiqueta `v2.0.0-rc2`.
- Entorno usado: Flutter 3.50.4, Dart 3.14.4 (la guía indica 3.44.9 / 3.12.2).

## Funcionalidades
- Alta, edición, eliminación y vaciado de movimientos.
- Autenticación con rutas protegidas.
- Repositorio Cloud Firestore por usuario y reglas de acceso.
- Clima de Cusco (Open-Meteo) con errores diferenciados y reintento.
- Panel con filtros, gráfica por categoría y saldo mensual.

## Ejecución
```bash
flutter pub get
flutter run --android-skip-build-dependency-validation
```
La opción es necesaria porque Flutter 3.50.4 exige Gradle 9.3.1 y el proyecto usa 9.1.0.

Modo demo (por defecto): `demo@unsaac.edu.pe` / `demo1234`. Los datos y la sesión se
guardan en memoria y se pierden al cerrar la app.

Modo Firebase (no verificado con un proyecto real): ejecutar `flutterfire configure`,
desplegar `firestore.rules` y usar `--dart-define=USE_FIREBASE=true`.

## Arquitectura
`presentation → domain ← data`, con `core` transversal. Los blocs reciben repositorios
por constructor. Detalle en `docs/ARQUITECTURA.md`.

## Verificación
```bash
flutter analyze
flutter test --coverage
flutter build appbundle --release --android-skip-build-dependency-validation
```
| Comprobación | Resultado (29/12/2026) |
|---|---|
| `flutter test` | 85 de 85 pruebas |
| Cobertura de líneas | 78.6 % |
| `flutter analyze` | 19 avisos informativos (`material.dart` obsoleto) |
| AAB | Generado (53.8 MB), firmado con clave de depuración |

## Firma de release
Copiar `android/key.properties.example` como `android/key.properties` y crear el keystore.
Sin ese archivo se usa la clave de depuración. No versionar claves ni contraseñas.

## Limitaciones conocidas
- Rótulos superpuestos en el eje de la gráfica mensual.
- Reglas sin probar en Firebase real ni en el emulador.
- Sin medición en DevTools ni ejecución de `tool/verificar_entrega.sh`.

## Uso de IA
La primera versión del código se generó con Claude (Anthropic) a partir de un solo pedido.
Ver `docs/bitacora_prompts.md`.
