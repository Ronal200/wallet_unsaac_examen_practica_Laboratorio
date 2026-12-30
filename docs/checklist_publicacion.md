# Checklist de publicación — Wallet UNSAAC RC 2

- [x] `version: 2.0.0+2` y `applicationId` `pe.edu.unsaac.wallet_unsaac`.
- [x] Permiso `INTERNET` en el manifiesto principal.
- [x] App ejecutada en un teléfono SM A566E (modo debug).
- [x] `key.properties.example`, firma condicional y `.gitignore`.
- [x] AAB generado (53.8 MB, clave de depuración).
- [ ] AAB firmado con keystore propio y verificado con `bundletool`.
- [ ] Reglas probadas con dos usuarios.
- [ ] `flutter analyze` sin observaciones (hay 19 avisos).
- [ ] Contenido de tienda: no aplica; no se publica.
- [x] `flutter test`: 85/85; cobertura 78.6 %.
- [x] Etiqueta `v2.0.0-rc2` publicada.
