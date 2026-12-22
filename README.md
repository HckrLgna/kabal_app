# Kabal 📊💳

> Tu cabal casero: control de gastos e ingresos con QRs siempre vigentes a la mano.

## 📌 Descripción

**Kabal** es una aplicación móvil en Flutter pensada para trabajadores independientes, comerciantes informales y personas que llevan su economía "a la cabal": con orden y sin complicaciones. Permite registrar ingresos y egresos, repartir el sueldo en sobres por porcentajes, visualizar el flujo de caja en un calendario y, como diferencial clave, **guardar y encontrar al instante los QRs de pago de cada banco, con su fecha de vigencia**.

El nombre juega con la jerga boliviana "estar a la cabal" (tener las cuentas claras).

## 🧩 Problema que resuelve

- Los QRs de pago (colegio, alquiler, proveedores, cobros) se pierden entre capturas de WhatsApp y la galería, y muchos cambian o vencen sin aviso.
- Las apps de finanzas existentes usan categorías genéricas que no reflejan la realidad del trabajo informal o independiente.
- Quien recibe un sueldo más ingresos extra no tiene una forma simple de repartirlo y comparar lo planificado contra lo gastado.

## 🎯 Propuesta de valor

- **Bóveda de QRs**: todos tus QRs organizados por banco, con estado de vigencia y acceso en un toque.
- **Movimientos en calendario**: tu mes de un vistazo, con filtros por categoría y banco.
- **Sobres por porcentajes**: plantillas que reparten un ingreso y lo comparan con tu gasto real.
- **Offline-first y liviana**: sin backend en el MVP, todo vive en el dispositivo.
- **Hecha para Bolivia**: catálogo de bancos locales y categorías de la economía informal.

## 🧭 Diseño de experiencia (Framework Octalysis)

| Core Drive | Aplicación en Kabal | Prioridad |
|---|---|---|
| CD1 Significado épico | Identidad de "estar a la cabal" en onboarding y mensajes | Media |
| CD2 Logro | Racha de meses a la cabal, % de sobres cumplidos, insignia por tener todos los QRs vigentes | Alta |
| CD3 Creatividad | Categorías, plantillas y filtros personalizables | Alta |
| CD4 Posesión | Bóveda personal de QRs que el usuario siente suya | Alta |
| CD5 Influencia social | Compartir QR de cobro con clientes | Post-MVP |
| CD6 Escasez | Cuenta regresiva de vigencia del QR | Media |
| CD7 Imprevisibilidad | Insights sorpresa (ej. "tu mes más ahorrador") | Baja |
| CD8 Evitar pérdida | Alertas antes de que un QR venza | Media |

**Principio de diseño:** priorizar los drives positivos (CD1-4) y usar los de presión (CD6-8) con moderación, para no generar ansiedad financiera.

## 🧱 Navegación principal

Barra inferior con cuatro pestañas:

| Pestaña | Contenido |
|---|---|
| **Inicio** | Resumen del mes: ingresos, egresos, saldo neto, progreso de sobres, QRs por vencer |
| **Movimientos** | Calendario mensual con filtros; alternable con lista clásica |
| **QR** | Bóveda de QRs en formato álbum |
| **Plan** | Plantillas de distribución, sobres y meta de ahorro |

## 🔳 Módulo QR (diferenciador)

**Bóveda independiente:** un QR existe por sí mismo y se vincula de forma opcional a una categoría o a una transacción.

**Vista álbum**
- Cuadrícula de tarjetas con alias, banco y vigencia.
- Chips de banco en la parte superior para filtrar con un toque; filtro adicional por categoría.
- Anillo de estado en cada tarjeta: 🟢 vigente · 🟡 por vencer · 🔴 vencido.
- Pulsación larga para activar **selección múltiple** (estilo Google Photos): renovar fecha, archivar, eliminar o cambiar de banco en lote.

**Visor a pantalla completa**
- Brillo al máximo automático y QR ampliado, listo para escanear.
- Muestra banco, alias, fecha de vencimiento y días restantes.

**Vigencia y alertas**
- Cada QR tiene fecha de expiración (opcional para QRs sin vencimiento).
- Notificación local X días antes del vencimiento (configurable, 7 por defecto).

## 📅 Módulo Movimientos

- Calendario mensual con indicadores por día (verde ingreso, rojo egreso).
- Al tocar un día se muestra el detalle de sus transacciones.
- Filtros combinables: tipo, categoría y banco.
- Acceso directo al QR vinculado desde cada transacción.

## 🏦 Bancos

- Catálogo precargado de bancos bolivianos, con color propio.
- El usuario puede agregar bancos personalizados (billeteras, cooperativas, etc.).
- Cada transacción y cada QR puede asociarse a un banco.

## 💼 Módulo Plan: plantillas y sobres

**Plantilla de distribución:** conjunto de categorías con un porcentaje cada una (ej. Necesidades 50%, Diversión 20%, Ahorro 20%, Inversión 10%). La suma de porcentajes no puede superar el 100%; el resto queda como "sin asignar".

**Sobres (presupuesto virtual):** al registrar un ingreso, el usuario elige una plantilla y la app reparte el monto en sobres por categoría. No se generan transacciones reales: el sobre es un monto planificado que se compara con el gasto real de esa categoría.

**Ingresos extra:** al registrar cualquier ingreso se puede aplicar la misma plantilla, otra distinta o dejarlo libre. Los sobres del mes acumulan todas las asignaciones.

**Seguimiento:** cada sobre muestra asignado, gastado y disponible, con barra de progreso.

## 🚀 Funcionalidades del MVP

**Núcleo financiero**
- [ ] Registro de transacciones (ingreso/egreso) con monto, fecha, categoría, banco y descripción
- [ ] Categorías predefinidas + personalizadas (nombre, ícono, tipo)
- [ ] Catálogo de bancos + bancos personalizados
- [ ] Edición y eliminación de transacciones
- [ ] Resumen mensual: ingresos, egresos, saldo neto, desglose por categoría
- [ ] Comparación básica entre meses

**Movimientos**
- [ ] Calendario mensual con detalle por día
- [ ] Filtros por categoría y banco
- [ ] Alternancia entre calendario y lista

**QR**
- [ ] Bóveda de QRs con vista álbum
- [ ] Filtro por banco y categoría
- [ ] Estados de vigencia (vigente, por vencer, vencido)
- [ ] Selección múltiple con acciones en lote
- [ ] Visor a pantalla completa con brillo máximo
- [ ] Vínculo opcional QR ↔ categoría/transacción
- [ ] Notificaciones locales de vencimiento

**Plan**
- [ ] Plantillas de distribución por porcentajes
- [ ] Sobres por ingreso, con seguimiento de gastado vs asignado
- [ ] Aplicación de plantilla a ingresos extra
- [ ] Meta de ahorro mensual (opcional en MVP)

## 🗂️ Modelo de datos (alto nivel)

**Banco**: id, nombre, color, es_predefinido

**Categoría**: id, nombre, tipo (ingreso/egreso), ícono, es_predefinida

**Transacción**: id, tipo, monto, fecha, categoria_id, banco_id (nullable), descripción, qr_id (nullable)

**QR**: id, alias, imagen (path local), banco_id, categoria_id (nullable), transaccion_id (nullable), fecha_expiración (nullable), archivado (bool)

**Plantilla**: id, nombre

**PlantillaItem**: id, plantilla_id, categoria_id, porcentaje

**Sobre**: id, transaccion_ingreso_id, plantilla_id (nullable), categoria_id, monto_asignado

> El estado de vigencia del QR (vigente / por vencer / vencido) se calcula a partir de `fecha_expiración`; no se almacena. El gasto de un sobre se calcula sumando los egresos de su categoría en el período.

## 🛠️ Stack técnico (MVP)

- **Framework**: Flutter
- **Almacenamiento local**: SQLite / Hive / Isar (a definir)
- **Notificaciones locales**: flutter_local_notifications
- **Imágenes**: image_picker
- **Control de brillo**: screen_brightness (visor de QR)
- **Gestión de estado**: a definir (Provider / Riverpod / Bloc)
- **Sin backend** en el MVP

## 📅 Roadmap post-MVP

- 🔲 Escaneo de QR con cámara para extraer datos (monto, entidad, referencia)
- 🔲 Compartir QR de cobro con clientes
- 🔲 Acceso rápido al QR desde widget de pantalla de inicio y atajo del ícono
- 🔲 Sincronización en la nube y respaldo multi-dispositivo
- 🔲 Exportación de reportes a Excel / PDF
- 🔲 Recomendaciones de ahorro basadas en patrones de gasto
- 🔲 Finanzas compartidas (familiar o de negocio)
- 🔲 Integración con BotLocal AI

## 📱 Plataforma objetivo

- Android (Google Play Store): prioridad MVP
- iOS: a evaluar según demanda

## 👤 Autor

Proyecto desarrollado por Lgna.

## 📄 Licencia

Por definir.