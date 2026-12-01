# Smart Card Manager — Control de Tarjetas y Presupuestos Inteligentes

Aplicación móvil bancaria desarrollada en **Flutter** con **Clean Architecture**, **Riverpod**, seguridad alineada a estándares bancarios (JWT Access/Refresh rotativo, almacenamiento cifrado, biometría + PIN fallback, enmascaramiento PAN y CVV dinámico con TTL) respaldada por una **API REST en Node.js + TypeScript + Zod**.

---

## Estructura del Monorepo

```text
smart_card_manager/
├── .github/workflows/ci.yml   # Pipeline CI/CD (Node.js + Flutter analyze, test, coverage, build)
├── backend/                   # API REST Node.js + Express + TypeScript + Zod + JWT
│   ├── src/
│   │   ├── config/            # Variables de entorno
│   │   ├── middleware/        # Auth JWT, validación Zod, manejo de errores
│   │   ├── routes/            # auth, cards, transactions, analytics
│   │   ├── schemas/           # Contratos estrictos Zod
│   │   ├── services/          # TokenService (rotación), CvvService (TTL), BankingAuthorizationEngine
│   │   └── storage/           # DataStore con persistencia JSON atómica + seed bancario
│   ├── tests/                 # Pruebas de integración Supertest + Vitest
│   └── Dockerfile
├── mobile/                    # App Flutter (Clean Architecture + Feature-First)
│   ├── lib/
│   │   ├── core/              # config, error, security, cache, network, theme, router, utils, widgets
│   │   ├── l10n/              # Internacionalización ES / EN (ARB + gen-l10n)
│   │   └── features/
│   │       ├── auth/          # Login, registro, JWT cifrado, biometría/PIN, seguridad
│   │       ├── cards/         # PAN masking, freeze/unfreeze, límites, CVV TTL, simulador en vivo
│   │       ├── transactions/  # Historial paginado, filtros con debounce, caché TTL offline
│   │       └── analytics/     # Control de presupuestos, gráfico donut CustomPainter, alertas 80%/100%
│   └── test/                  # Pruebas unitarias y de widgets
└── docs/
    ├── analisis_brechas_rubrica.md
    ├── architecture_and_security.md
    ├── guia_sustentacion_panel.md
    └── ficha_tecnica_borrador.md
```

---

## Credenciales Demo BAM

- **Correo:** `cliente@bam.com.gt`
- **Contraseña:** `Bam2026!`
- **PIN de seguridad (respaldo biométrico en emulador/desktop):** `1234`

---

## Cómo ejecutar localmente

### 1. Levantar el Backend Node.js

```bash
cd backend
npm install
npm run dev
```

El servidor inicia en `http://localhost:3000` (health check en `GET /health`).
Para ejecutar pruebas y validación de tipos del backend:

```bash
npm run typecheck
npm test
npm run build
```

### 2. Ejecutar la App Flutter

```bash
cd mobile
flutter pub get
flutter gen-l10n
flutter run
```

> **Nota de red:**
> - En **iOS Simulator / macOS / Web**, apunta automáticamente a `http://localhost:3000/api/v1`.
> - En **Android Emulator**, apunta automáticamente a `http://10.0.2.2:3000/api/v1`.
> - Para un servidor remoto o dispositivo físico:
>   `flutter run --dart-define=API_BASE_URL=https://tu-backend.onrender.com/api/v1`

### 3. Calidad y Pruebas en Flutter

```bash
cd mobile
flutter analyze --fatal-infos
flutter test --coverage
```
