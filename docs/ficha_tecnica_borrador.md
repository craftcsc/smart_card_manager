# Borrador para Ficha Técnica BAM (`Plantilla_Ficha_Tecnica_Flutter (1).docx`)

Copia estos textos directamente en los campos en gris de la plantilla oficial (lenguaje claro y orientado a negocio):

---

## 1. Integrantes
- **Nombre completo:** Estuardo Santos *(completar con los nombres de todos los integrantes si aplica)*

## 2. Formación
- **Formación:** Flutter

## 3. Reto
En la operación diaria de banca digital, los tarjetahabientes requieren mayor control inmediato sobre sus tarjetas de crédito y débito para prevenir fraudes y administrar sus gastos mensuales sin depender de llamadas al centro de atención. Actualmente, bloqueos temporales, ajustes de límites por rubro, consultas de movimientos con alta volumetría y validación de compras en línea representan fricciones frecuentes para el cliente y carga operativa para los canales de soporte del banco. El reto consistió en diseñar y construir una aplicación móvil segura, escalable y de alto rendimiento que centralice la autogestión de tarjetas y el control inteligente de presupuestos en tiempo real.

## 4. Solución
Se desarrolló **Smart Card Manager**, una aplicación móvil en **Flutter** conectada a una **API REST en Node.js (TypeScript)** que permite al cliente autogestionar sus tarjetas de forma segura desde un solo lugar:
- **Acceso y seguridad bancaria:** Inicio de sesión con tokens JWT (acceso y refresco con rotación), almacenamiento cifrado en el dispositivo y confirmación biométrica (con respaldo PIN) para acciones sensibles.
- **Control de tarjetas en tiempo real:** Visualización con enmascaramiento del número de tarjeta (PAN), congelamiento y descongelamiento instantáneo, activación/desactivación por canal (en línea, sin contacto, internacional), límites de gasto por categoría y generación de CVV dinámico temporal con expiración automática (TTL).
- **Historial eficiente de movimientos:** Consulta paginada con búsqueda, filtros por categoría y estado, y caché local para mantener una experiencia fluida incluso con conectividad intermitente.
- **Control de presupuestos:** Panel visual que compara el gasto acumulado frente a los límites definidos por el cliente, con alertas preventivas al acercarse o superar el tope mensual.
- **Calidad y entrega automatizada:** Arquitectura limpia modular por funcionalidades, pruebas automatizadas (móvil y backend) y pipeline de integración continua en GitHub Actions.

## 5. ¿Cómo se implementará esta solución en los procesos de BAM?
La solución puede integrarse como un módulo independiente dentro de la **App Móvil de BAM (Banca de Personas / Medios de Pago)**:
1. **Áreas involucradas:** Equipos de Canales Digitales (Mobile), Medios de Pago / Core de Tarjetas, Arquitectura Empresarial, Ciberseguridad y QA.
2. **Pasos para puesta en marcha:**
   - Integrar la capa de datos del módulo con el API Gateway corporativo y el proveedor de identidad (OAuth2/OIDC) de BAM sin modificar la interfaz ni la lógica de dominio.
   - Conectar los endpoints de congelamiento, límites y CVV dinámico con el procesador de tarjetas del banco.
   - Ejecutar pruebas de seguridad (pentesting/OWASP), validación de cumplimiento PCI-DSS y piloto controlado con usuarios internos antes del despliegue gradual por *feature flags*.
3. **Recursos y aprobaciones:** Revisión de arquitectura y ciberseguridad de BAM, ambientes de certificación del procesador de tarjetas y pipeline corporativo de publicación en App Store y Google Play.

## 6. Beneficios para la compañía
- **Reducción de fraude y contracargos:** El congelamiento inmediato, el CVV dinámico temporal y el bloqueo por canal/categoría disminuyen la exposición ante uso no autorizado.
- **Menor carga en Contact Center:** Mayor tasa de autogestión del cliente para bloqueos temporales, consulta de movimientos y configuración de topes.
- **Mejor experiencia y retención de clientes:** Interfaz clara, rápida, responsiva y bilingüe (español/inglés) con visibilidad en tiempo real de la salud financiera mensual.
- **Menor costo de mantenimiento y evolución:** La arquitectura limpia modular y la automatización de pruebas/CI aceleran la incorporación de nuevas funcionalidades reduciendo errores en producción.

## 7. Evidencias sugeridas (máximo 4 capturas)
1. **Evidencia 1:** Pantalla de inicio de sesión seguro y módulo *Mis Tarjetas* con PAN enmascarado, estado de tarjeta y generación de CVV dinámico temporal con contador TTL.
2. **Evidencia 2:** Configuración de controles por canal y límites de consumo por categoría (con confirmación biométrica/PIN) + resultado del simulador de reglas de autorización bancaria.
3. **Evidencia 3:** Historial paginado de movimientos con filtros activos, estados de autorización (aprobadas/rechazadas) y caché local.
4. **Evidencia 4:** Panel de *Control de Presupuestos* con gráfico visual de distribución de gastos, barras de avance frente a límites y ejecución exitosa del pipeline CI/CD en GitHub Actions.
