# Análisis de Brechas: Proyecto de Clase vs. Smart Card Manager (Entrega Final BAM)

Este documento evalúa el proyecto trabajado durante el curso (`flutterv2_90013715`) frente a:
1. **Alcance elegido**: *Smart Card Manager — Control de Tarjetas y Presupuestos Inteligentes*.
2. **Rúbrica Panel Técnico Acelera TI — Flutter (BAM)** (12 competencias, 35.0 puntos ponderados).
3. **Ficha Técnica del Reto y la Solución (BAM)**.

---

## 1. Diagnóstico General

El proyecto de clase (`flutterv2_90013715`) es una **app de E-commerce con Firebase + backend Python (FastAPI)**. Aunque sirve como referencia de varias prácticas aprendidas en clase (Riverpod, GoRouter, Freezed, i18n, estructura por features), **no cumple con el dominio ni con los requisitos técnicos clave del proyecto final elegido**, por lo que construir `smart_card_manager` desde una arquitectura limpia en una carpeta nueva es la decisión correcta.

---

## 2. Evaluación Competencia por Competencia (Rúbrica BAM — 35 pts)

| # | Competencia | Peso | Estado en `flutterv2_90013715` | Brecha para **Smart Card Manager** | Qué construiremos en `smart_card_manager` |
|---|---|---:|---|---|---|
| 1 | **Arquitectura Mobile** | 4.0 | ⚠️ Parcial (`ecommerce` tiene capas; `auth` y `transactions` acoplan Firebase directamente sin interfaces ni UseCases) | Falta separación estricta `Data / Domain / Presentation` con `UseCases` y contratos de repositorio en los 4 features | Clean Architecture completa en `auth`, `cards`, `transactions`, `analytics`: Entities, Repository Interfaces, UseCases, DTOs/Mappers, DataSources (Remote + Local), Presentation |
| 2 | **Manejo de Estado** | 3.0 | ✅ Base buena (Riverpod) | Falta consistencia en estados explícitos (`AsyncValue`, estados paginados con error parcial, optimización con `.select()`) | Riverpod con `AsyncNotifier`/`Notifier`, estados sellados/inmutables, invalidación reactiva entre `cards`, `transactions` y `analytics` |
| 3 | **Desarrollo de UI/UX y Responsividad** | 2.0 | ⚠️ Básico (solo `lightTheme`, strings hardcodeados en `transactions`, sin breakpoints tablet/web) | Falta diseño bancario corporativo, tema claro/oscuro, responsividad real (`LayoutBuilder` + navegación adaptativa) y 100% i18n ES/EN | Design System bancario (Light/Dark), `NavigationBar` en móvil / `NavigationRail` en tablet-web, tarjetas interactivas animadas, gráficos limpios y 100% localizado ES/EN |
| 4 | **Integración Backend** | 4.0 | ❌ No cumple (Python FastAPI de e-commerce + Firestore directo) | Se requiere **API REST en Node.js** con endpoints protegidos, validación estricta y reglas de autorización bancaria | Backend Node.js (Express + TypeScript + Zod + JWT + Helmet + Rate Limit) + cliente `Dio` en Flutter con interceptores (auth, refresh automático con cola en 401, retry/timeout, mapeo de errores `AppFailure`) |
| 5 | **Seguridad y Autenticación** | 3.0 | ❌ No cumple (Firebase Auth básico; sin JWT propio, sin almacenamiento cifrado, sin biometría ni PAN masking) | Faltan JWT access+refresh, `flutter_secure_storage`, confirmación biométrica (`local_auth`), enmascaramiento PAN y CVV dinámico con TTL | Auth JWT completa (access 15m + refresh rotativo 7d con revocación), `flutter_secure_storage` (Keychain/Keystore), `local_auth` + PIN fallback para operaciones sensibles, PAN masking (`**** **** **** 4532`), sanitización de logs y documento OWASP Mobile |
| 6 | **Modularización y Escalabilidad** | 4.0 | ⚠️ Parcial (features mezclados `ecommerce`/`shop`, carpetas vacías) | Se requiere estructura limpia, escalable por equipos y documentación de estrategia Monorepo vs Microrepo | Monorepo limpio (`mobile/`, `backend/`, `docs/`, `.github/`), features 100% desacoplados con barrel files y `core/` modular (network, security, cache, theme, router, l10n, error) |
| 7 | **Calidad de Código y Buenas Prácticas** | 4.0 | ⚠️ Básico (`analysis_options.yaml` por defecto, excepciones como `String`) | Faltan reglas lint estrictas, manejo de errores tipado (SOLID + `sealed class AppFailure`), sin código muerto | `analysis_options.yaml` estricto, `AppFailure` sellado (Dart 3), SOLID aplicado y `flutter analyze` con 0 warnings |
| 8 | **Testing y Calidad** | 2.0 | ❌ Crítico (solo 1 archivo con 3 tests unitarios de serialización; 0 widget tests, 0 backend tests) | Se requieren pruebas unitarias, de widgets, de providers/usecases, de backend y reporte de cobertura | Suite amplia: Unit Tests (usecases, repos, PAN masking, JWT refresh, cálculos de presupuesto), Widget Tests (Login, CardControls, Transactions, Analytics), Backend Integration Tests (Supertest/Vitest) y cobertura con `lcov` |
| 9 | **DevOps y CI/CD** | 2.0 | ❌ Inexistente (no existe `.github/workflows`) | Se requiere pipeline de GitHub Actions con análisis estático, pruebas y build automático | `.github/workflows/ci.yml` con jobs paralelos: Flutter (`analyze` + `test --coverage` + `build`) y Node.js (`typecheck` + `test` + `build`), más `Dockerfile` para backend |
| 10 | **Uso de IA en Desarrollo** | 1.0 | ❌ No documentado | Se evalúa criterio técnico sobre cómo usar IA, validar código y mitigar riesgos en banca | Documento `docs/ai_usage_and_governance.md` con flujo de validación, prompts efectivos y controles de seguridad bancaria |
| 11 | **Performance y Optimización** | 2.0 | ⚠️ Básico (solo paginación Firestore sin caché local ni optimizaciones de render) | Falta caché local con TTL/offline fallback, debounce en filtros, `RepaintBoundary` y `.select()` | Caché local con TTL + stale-while-revalidate, paginación infinita + debounce en búsqueda, `const`, `RepaintBoundary` en gráficos/tarjetas y guía de medición en Flutter DevTools |
| 12 | **Sustentación Técnica** | 4.0 | ⚠️ Parcial (`technical_decisions.md` antiguo de e-commerce) | Falta documentación actualizada para el panel BAM + contenido listo para la Ficha Técnica `.docx` | `docs/architecture.md`, `docs/technical_decisions.md`, `docs/security_owasp.md`, `docs/guia_sustentacion_panel.md` y borrador completo de la **Ficha Técnica BAM** |

---

## 3. ¿Es necesario conectarse a algún servicio externo adicional?

### Servicios Obligatorios: **NINGUNO externo de pago ni de terceros frágiles**
El proyecto **no requiere** Firebase, AWS, Stripe ni bases de datos pagas en la nube para cumplir al 100% la rúbrica y los requisitos:
- **Backend REST en Node.js**: Se ejecuta localmente (o desplegado en capa gratuita) con persistencia real en archivo JSON/SQLite local + datos semilla bancarios realistas, validaciones Zod, JWT con rotación y motor de reglas de autorización bancaria (valida tarjeta congelada, límite por categoría, límite mensual y CVV dinámico vigente con TTL).
- **GitHub + GitHub Actions**: Gratuito; es el único servicio externo recomendado para mostrar el pipeline de CI/CD corriendo en verde durante la sustentación.

### Servicios Opcionales (Valor Agregado para el Panel BAM)
1. **Despliegue gratuito del Backend Node.js (Render / Railway / Fly.io)**: Útil si deseas probar la app desde un teléfono físico durante el panel sin depender del Wi-Fi local. Se incluirá `Dockerfile` y soporte para `--dart-define=API_BASE_URL=...`.
2. **Notificaciones Locales (`flutter_local_notifications`)**: Permiten simular alertas bancarias en tiempo real (tarjeta congelada, alerta al superar el 80%/100% del presupuesto, compra rechazada por regla de autorización) sin necesitar configuración externa de Firebase, dejando documentada la evolución a FCM/APNs en producción.
3. **¿Por qué NO usar Firebase Auth en este proyecto?** Porque el alcance define explícitamente **JWT (acceso y refresco) + API REST en Node.js**. En un entorno bancario como BAM, el banco necesita control total sobre la emisión, expiración corta, rotación y revocación inmediata de tokens JWT y reglas de autorización en su propia infraestructura.
