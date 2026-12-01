# Arquitectura, Seguridad Bancaria y Performance — Smart Card Manager

## 1. Arquitectura Mobile (Clean Architecture + Feature-First)

Cada feature (`auth`, `cards`, `transactions`, `analytics`) se aísla en tres capas estrictas siguiendo la Regla de Dependencia:

```text
Presentation (Screens, Widgets, Riverpod Notifiers)
        │ depende de
        ▼
Domain (Entities inmutables, Repository Interfaces, UseCases)  ← Dart puro
        ▲ implementado por
        │
Data (DTOs/Mappers, RemoteDataSource/Dio, LocalCacheService)
```

### Principios SOLID aplicados
- **S (Single Responsibility):** Cada `UseCase` encapsula una única operación de negocio (ej. `LoginUseCase`, `UpdateCategoryLimitsUseCase`, `SimulatePurchaseUseCase`).
- **O (Open/Closed):** Nuevas fuentes de datos (ej. SQLite, GraphQL, Core Bancario BAM) implementan las interfaces de `domain/repositories/` sin modificar `presentation/` ni `domain/`.
- **L (Liskov Substitution):** `SecureTokenStorage` y `BiometricService` son interfaces sustituibles por mocks en pruebas o por implementaciones alternativas.
- **I (Interface Segregation):** Cada módulo declara su propio contrato de repositorio enfocado (`AuthRepository`, `CardRepository`, `TransactionRepository`, `AnalyticsRepository`).
- **D (Dependency Inversion):** Riverpod inyecta implementaciones concretas en interfaces abstractas; ningún widget instancia `Dio`, `FlutterSecureStorage` ni repositorios directamente.

---

## 2. Seguridad y Alineación OWASP Mobile Top 10

| Riesgo OWASP Mobile | Medida implementada en Smart Card Manager |
|---|---|
| **M1 — Uso indebido de credenciales** | Autenticación JWT con `accessToken` corto (15 min) + `refreshToken` rotativo (7 días) con detección de reuso: si un token revocado se reutiliza, el backend revoca **todas** las sesiones del usuario. |
| **M3 — Autenticación/Autorización insegura** | Rutas protegidas por `GoRouter` redirect guards + middleware Bearer JWT en backend + confirmación biométrica (`local_auth`) con respaldo PIN verificado en servidor para congelar tarjetas, revelar BIN/PAN, cambiar límites y generar CVV dinámico. |
| **M4 — Validación insuficiente de entrada** | Validación doble: en `UseCases` de Flutter y validación estricta de esquemas con **Zod** en cada endpoint REST del backend. |
| **M5 — Comunicación insegura** | Cabeceras de seguridad (`helmet`), `rate-limit` en login, timeouts en `Dio` y soporte `--dart-define=API_BASE_URL` para HTTPS en producción (con ruta clara a Certificate Pinning en despliegue BAM). |
| **M9 — Almacenamiento inseguro de datos** | Tokens JWT almacenados exclusivamente en `flutter_secure_storage` (iOS Keychain / Android EncryptedSharedPreferences). El caché local (`LocalCacheService`) **nunca** guarda tokens, PAN completo ni CVV dinámico (`serializeCardForCache` remueve `dynamicCvv`). |
| **Privacidad PCI-DSS** | El backend jamás retorna el PAN de 16 dígitos; solo envía `maskedPan` (`•••• •••• •••• 4821`), `panBin` y `panLast4`. |

---

## 3. Escalabilidad en Equipos Grandes (Monorepo vs Microrepo)

- **Estado actual:** Monorepo limpio (`mobile/`, `backend/`, `docs/`, `.github/`) que permite contratos sincronizados y un solo pipeline de CI/CD.
- **Evolución en BAM (múltiples squads):**
  - Convertir `core/` (Design System, Networking, Seguridad) y cada feature en **paquetes Dart independientes** gestionados con **Melos** dentro del monorepo corporativo, o extraer el Design System BAM a un microrepo/paquete privado versionado por SemVer.
  - Cada squad (Tarjetas, Movimientos, Presupuestos, Onboarding) desarrolla sobre su feature con `CODEOWNERS` y contratos de repositorio definidos.

---

## 4. Performance y Optimización

1. **Paginación infinita + lazy loading:** `TransactionsScreen` usa `ListView.builder` + `ScrollController` con umbral de 220px y `page`/`limit` en la API.
2. **Debounce en búsqueda:** 350ms de espera antes de consultar la API, evitando ráfagas de requests mientras el usuario escribe.
3. **Caché local con TTL y resiliencia offline:** `LocalCacheService` almacena respuestas con expiración (3-5 min), sirve caché fresca instantáneamente, permite `allowStale: true` si falla la red y se invalida automáticamente al mutar límites o simular compras.
4. **Optimización de renderizado:**
   - `RepaintBoundary` aislando `BankCardWidget` (con timer del CVV cada segundo) y `BudgetDonutChart` (`CustomPainter`).
   - `ref.watch(...select(...))` en router y pantallas para evitar reconstrucciones globales.
   - Constructores `const` reforzados por `analysis_options.yaml`.
5. **Medición:** Se perfila con **Flutter DevTools** (Performance Overlay, Widget Rebuild Stats, Network Inspector y Memory tab).

---

## 5. Uso Estratégico y Gobernanza de IA en Desarrollo

- **Cómo se utilizó IA:** Aceleración de boilerplate arquitectónico, generación de casos de prueba (unit, widget e integración) y revisión de reglas de seguridad OWASP.
- **Validación humana y automatizada:** Todo código generado se valida mediante `flutter analyze --fatal-infos`, `tsc --noEmit`, suite de pruebas automatizadas (Flutter + Vitest/Supertest) y revisión manual de lógica bancaria crítica.
- **Casos reales detectados y corregidos durante la validación técnica:**
  1. **Compatibilidad Xcode / iOS SDK 27.2:** Al compilar para simulador se detectó `IPHONEOS_DEPLOYMENT_TARGET = 13.0` incompatible; se corrigió en `Podfile` (`post_install`) y `Runner.xcodeproj` fijando mínimo `15.0`.
  2. **Biometría Android (`local_auth`):** Se actualizó `MainActivity.kt` de `FlutterActivity` a `FlutterFragmentActivity` y se añadieron permisos `USE_BIOMETRIC` y `NSFaceIDUsageDescription`.
  3. **Seguridad de visualización:** Se añadió auto-ocultamiento del PAN revelado tras 15 segundos y exclusión estricta de `dynamicCvv` en `LocalCacheService`.
  4. **Calidad Dart 3.11:** Se resolvieron exhaustivamente todos los avisos del analizador (`use_null_aware_elements`, `DioExceptionType` exhaustivo) hasta lograr `0 issues` con `--fatal-infos`.
- **Control de riesgos en banca:** Nunca se introducen PANs reales, credenciales productivas ni secretos de BAM en prompts; se aplican linters estrictos y pruebas de contratos para evitar alucinaciones o regresiones silenciosas.
