# Revisión de seguridad — Wallet UNSAAC RC 2

Revisión estática; no es un pentest.

## Sesión y rutas
| Control | Evidencia | Resultado |
|---|---|---|
| Rutas privadas sin sesión | `authRedirect`, pruebas del hito 2 | Aprobado en pruebas |
| Restauración de sesión | Pruebas del hito 2 | No comprobada con Firebase real |
| Cierre de sesión | Prueba manual en modo demo | Vuelve al acceso |

## Reglas de Firestore
Ver `firestore.rules`: acceso solo si `request.auth.uid == uid`, con validación de campos.
Comprobadas de forma estática (`hito3_rules_test.dart`). No probadas con dos usuarios en
Firebase ni en el emulador.

El modo demo usa una sola lista en memoria y no aísla datos entre cuentas.

## Secretos
`git ls-files | Select-String "key.properties|\.jks|google-services"` solo mostró
`android/key.properties.example`. No se hizo una auditoría completa del historial.

## Riesgos pendientes
- Verificar las reglas en un proyecto real.
- El AAB está firmado con la clave de depuración: no sirve para publicar.
