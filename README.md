sdssad# Kabal 📊💳

> Kabal casero: control de gastos e ingresos con QRs siempre vigentes a la mano.

## 📌 Descripción

**Kabal** es una aplicación móvil desarrollada en Flutter, pensada para trabajadores independientes, comerciantes informales y personas que llevan su economía "a la cabal" — con orden, pero sin complicaciones. Permite registrar ingresos y egresos con categorías personalizables, visualizar el flujo de caja mensual, y —como diferencial clave— asociar códigos QR de pago a transacciones recurrentes con fecha de vigencia, evitando la práctica común de buscar QRs viejos en capturas de pantalla.

El nombre **Kabal** juega con la jerga boliviana "estar a la cabal" (tener las cuentas claras, estar en orden) y "kabal casero", como quien lleva las cuentas de la casa o el negocio con precisión, sin depender de terceros.

## 🎯 Propuesta de valor

- **Flujo de caja simple y visual**: sabe en segundos cómo le fue en el mes, sin hojas de cálculo.
- **Categorías con sugerencias, pero 100% personalizables**: colegio, ahorro, mercadería, alquiler de puesto, pasajes, etc.
- **QRs de pago siempre vigentes**: cada transacción recurrente (mensualidad, alquiler, proveedor) puede tener su propio QR con fecha de expiración y alerta previa al vencimiento.
- **Liviana y offline-first**: sin backend obligatorio para el MVP, todo funciona de forma local.
- **Pensada para la informalidad boliviana**: categorías y flujos que reflejan cómo trabaja realmente un comerciante, taxista o profesional independiente local.

## 🧩 Problema que resuelve

En Bolivia es común manejar QRs de pago para mensualidades, alquileres o cobros a clientes, pero estos suelen perderse entre capturas de pantalla de WhatsApp o galería, y muchos QRs cambian o expiran sin aviso. Al mismo tiempo, las apps de finanzas personales existentes usan categorías genéricas (Netflix, Spotify, gimnasio) que no reflejan la realidad de quienes trabajan de manera informal o semi-informal. Kabal une ambos problemas en una sola herramienta: control financiero + gestión de comprobantes de pago.

## 🚀 Funcionalidades del MVP

- [x] Registro de transacciones (ingreso/egreso) con monto, fecha, categoría y descripción opcional, guardado localmente en SQLite
- [ ] Categorías predefinidas + creación de categorías personalizadas (nombre, ícono, tipo)
- [x] Asociación opcional de una imagen QR a cada transacción
- [x] Definición obligatoria de fecha de vigencia al asociar un QR
- [ ] Vista de "QR vigente" en pantalla completa, listo para escanear
- [ ] Notificación local de vencimiento próximo de QR
- [ ] Resumen mensual: total ingresos, egresos, saldo neto, desglose por categoría
- [ ] Historial y comparación básica entre meses
- [x] Consulta, edición y eliminación de transacciones
- [ ] Meta de ahorro mensual con seguimiento de progreso (opcional en MVP)

## 🗂️ Modelo de datos (alto nivel)

**Transacción**
- id
- tipo (ingreso / egreso)
- monto
- fecha
- categoría_id
- descripción (opcional)
- qr_imagen_path (nullable; ruta local dentro del almacenamiento privado de la app)
- qr_vigencia (nullable; obligatoria si se adjunta una imagen QR)

**Categoría**
- id
- nombre
- tipo (ingreso / egreso)
- ícono
- es_predefinida (bool)

La imagen del QR se copia al almacenamiento privado de la app y cada movimiento guarda su ruta y fecha de vigencia en SQLite. La asociación es opcional por movimiento.

## 🛠️ Stack técnico (MVP)

- **Framework**: Flutter
- **Almacenamiento local**: SQLite para transacciones; imágenes QR en el almacenamiento privado de la app
- **Notificaciones locales**: flutter_local_notifications
- **Manejo de imágenes**: image_picker (para cargar QR desde galería o cámara)
- **Sin backend obligatorio**: la app funciona 100% offline en el MVP
- **Gestión de estado**: `setState` para el MVP; acceso a datos mediante un repositorio inyectable

## 📅 Roadmap futuro (post-MVP)

- 🔲 Escaneo automático de QR con cámara para extraer datos (monto, entidad, referencia)
- 🔲 Sincronización en la nube y respaldo multi-dispositivo
- 🔲 Exportación de reportes a Excel / PDF
- 🔲 Recomendaciones automáticas de ahorro basadas en patrones de gasto
- 🔲 Modo multiusuario / finanzas compartidas (familiar o de negocio)
- 🔲 Widgets de inicio rápido (Android home screen) para registrar gasto en un toque
- 🔲 Integración con BotLocal AI para negocios que ya usan el ecosistema

## 📱 Plataforma objetivo

- Android (Google Play Store) — prioridad MVP
- iOS — evaluado a futuro según demanda

## 👤 Autor

Proyecto desarrollado por Lgna como parte de portafolio personal / proyecto independiente.

## 📄 Licencia

Por definir.