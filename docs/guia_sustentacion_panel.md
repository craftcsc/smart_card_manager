# Guía de Sustentación — Panel Técnico Flutter (BAM)

Respuestas directas y defendibles para cada una de las 12 competencias de la rúbrica BAM.

---

### 1. Arquitectura Mobile (4.0 pts)
- **¿Cómo estructuraste las capas (Data, Domain, UI)?**
  Cada feature (`auth`, `cards`, `transactions`, `analytics`) contiene `domain/` (entidades inmutables, interfaces de repositorios y `UseCases`), `data/` (DTOs/parsers, `RemoteDataSource` con Dio y repositorios con caché TTL) y `presentation/` (Notifiers Riverpod, pantallas y widgets).
- **¿Cómo desacoplaste la lógica de negocio?**
  La lógica y validaciones residen en `UseCases` y entidades puras de Dart (`DynamicCvv.remainingSeconds`, `BudgetSummary.overallAlertLevel`, `PanMasker`), sin depender de Flutter ni de Dio.
- **¿Cómo agregarías un nuevo feature sin afectar otros?**
  Creando `lib/features/<nuevo>/`, registrando su ruta en `app_router.dart` e inyectando sus providers. La sincronización entre módulos se realiza mediante eventos ligeros (`bankingDataVersionProvider`) en lugar de acoplar notifiers entre sí.

### 2. Manejo de Estado (3.0 pts)
- **¿Por qué Riverpod?**
  Compile-safe, sin dependencia de `BuildContext`, facilita inyección de dependencias para testing (`ProviderScope.overrides`), soporta `AsyncNotifier` nativo para estados `loading/data/error` y `.select()` para reconstrucciones granulares.
- **¿Cómo manejas loading, error y éxito / cómo evitas estados inconsistentes?**
  Usando objetos de estado inmutables (`Equatable`), `AsyncValue` en analíticas y `Result<T>` sellado (Dart 3) que fuerza a manejar éxito y `AppFailure` en tiempo de compilación. Las mutaciones bloquean acciones concurrentes con `isActionInProgress`.

### 3. Desarrollo de UI/UX y Responsividad (2.0 pts)
- **Responsividad:** `ResponsiveScaffold` adapta `NavigationBar` (<768px) a `NavigationRail` (>=768px / extendido >=1100px), y `LayoutBuilder` en `CardsScreen` y `AnalyticsScreen` alterna entre 1 y 2 columnas en tablet/web.
- **Tematización:** `AppTheme` con Material 3 Light y Dark inspirados en paleta bancaria BAM, persistido en `SharedPreferences`.
- **Internacionalización:** `flutter gen-l10n` con archivos ARB (`app_es.arb` y `app_en.arb`) y selector en vivo en la pantalla de Seguridad.

### 4. Integración Backend (4.0 pts)
- **Consumo de APIs y desacoplamiento:** Cliente `Dio` centralizado con `JwtAuthInterceptor`, `RemoteDataSource` por módulo, validación estricta con **Zod** en Node.js y conversión DTO → Entidad de dominio en `data/models/`.
- **Manejo de errores:** `mapDioExceptionToFailure` transforma timeouts, 401, 400 y 422 (reglas bancarias) en subclases selladas de `AppFailure`.

### 5. Seguridad y Autenticación (3.0 pts)
- **JWT + Refresh:** `accessToken` de 15m + `refreshToken` de 7d rotativo. El interceptor maneja 401 con un `Completer` (single-flight lock) para evitar múltiples refreshes paralelos; si un refresh revocado se reutiliza, el backend revoca toda la sesión del usuario.
- **Almacenamiento cifrado y biometría:** Tokens en `flutter_secure_storage` (Keychain/Keystore), `local_auth` con fallback PIN verificado en backend, PAN enmascarado y CVV dinámico con TTL.

### 6. Modularización y Escalabilidad (4.0 pts)
- Monorepo estructurado (`mobile/`, `backend/`, `docs/`, `.github/`). Para múltiples squads en BAM, los features y `core/` pueden promoverse a packages internos con **Melos**, manteniendo contratos estables y despliegues independientes del Design System.

### 7. Calidad de Código y Buenas Prácticas (4.0 pts)
- `analysis_options.yaml` estricto (`always_declare_return_types`, `avoid_print`, `avoid_dynamic_calls`, `unawaited_futures`), Dart 3 `sealed class` para errores/resultados, cero warnings en `flutter analyze --fatal-infos` y TypeScript `strict: true` en backend.

### 8. Testing y Calidad (2.0 pts)
- **Priorización:** Reglas de seguridad (PAN masking, rotación/reuso JWT, CVV TTL), reglas de autorización bancaria (tarjeta congelada, límites por categoría), caché TTL, casos de uso y flujos críticos de UI (Login, Tarjeta, Analíticas).
- **Cobertura y CI:** `flutter test --coverage` + `vitest run` automatizados en cada push/PR.

### 9. DevOps y CI/CD (2.0 pts)
- Pipeline en `.github/workflows/ci.yml` con jobs paralelos para Node.js y Flutter (análisis estático, tests, cobertura como artifact y compilación de APK debug), más `Dockerfile` multi-stage para el backend. Versionamiento SemVer (`MAJOR.MINOR.PATCH+BUILD`) y flujo Trunk-Based / PR protegidos.

### 10. Uso de IA en Desarrollo (1.0 pt)
- Uso crítico para acelerar scaffolding, pruebas y checklists OWASP, validando siempre con análisis estático, pruebas de integración y revisión manual sin exponer datos reales del banco.

### 11. Performance y Optimización (2.0 pts)
- Paginación infinita (`ListView.builder`), debounce de 350ms, caché local con TTL e invalidación selectiva, `RepaintBoundary` en tarjeta con timer y gráfico donut `CustomPainter`, y `.select()` en Riverpod.

### 12. Sustentación Técnica (4.0 pts)
- **Demo en vivo recomendada (3 minutos):**
  1. Login con cuenta demo BAM (`cliente@bam.com.gt`) y mostrar almacenamiento cifrado JWT.
  2. Mostrar tarjeta con PAN enmascarado → confirmar biometría/PIN → revelar BIN/últimos 4 y generar **CVV dinámico con cuenta regresiva**.
  3. Usar **Simulador de compra**: primero con la tarjeta activa y CVV válido (APROBADA + código `AUTH`), luego congelar la tarjeta en tiempo real e intentar otra compra (RECHAZADA por `CARD_FROZEN`), o exceder un límite de categoría (`CATEGORY_LIMIT_EXCEEDED`).
  4. Pasar a **Movimientos** (ver la transacción nueva inmediatamente, filtrar por Rechazadas/Categoría y probar búsqueda) y a **Presupuesto** (ver el gráfico y alertas actualizados reactivamente).
