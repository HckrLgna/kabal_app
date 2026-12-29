# Kabal 📊💳

> Tu cabal casero: control de gastos e ingresos con sobres inteligentes y QRs siempre a la mano.

## 📌 Descripción

**Kabal** es una aplicación móvil en Flutter pensada para trabajadores independientes, comerciantes informales y personas que llevan su economía "a la cabal": con orden y sin complicaciones. Permite registrar ingresos y egresos, repartir cada ingreso en **sobres por porcentajes** que se descuentan solos al gastar, y tener en cada categoría su **QR de pago o cobro** con fecha de vigencia.

El nombre juega con la jerga boliviana "estar a la cabal" (tener las cuentas claras).

## 🧩 Problema que resuelve

- Los QRs de pago (colegio, alquiler, proveedores) y de cobro (ventas) se pierden entre capturas de WhatsApp y la galería, y muchos cambian o vencen sin aviso.
- Las apps de finanzas usan categorías genéricas que no reflejan el trabajo informal o independiente.
- No hay una forma simple de repartir un sueldo más ingresos extra y saber, en cada momento, cuánto queda para gastar en cada rubro.

## 🎯 Propuesta de valor

- **Sobres por porcentajes**: plantillas personalizables que reparten tus ingresos y se descuentan automáticamente con cada gasto.
- **Saber cuánto te queda**: saldo disponible por categoría y disponible por día.
- **Alertas inteligentes**: aviso cuando un sobre se agotará antes de fin de mes, según tu ritmo real de gasto.
- **QR en cada categoría**: el QR correcto, vigente y a un toque.
- **Offline-first y liviana**: sin backend en el MVP.
- **Hecha para Bolivia**: catálogo de bancos locales y categorías de la economía informal.

## 🧭 Diseño de experiencia (Framework Octalysis)

| Core Drive | Aplicación en Kabal | Prioridad |
|---|---|---|
| CD1 Significado épico | Identidad de "estar a la cabal" en onboarding y mensajes | Media |
| CD2 Logro | Barras de progreso por sobre, celebración al cerrar el mes dentro del presupuesto, insignia por QRs vigentes | Alta |
| CD3 Creatividad | Categorías, colores, plantillas y filtros personalizables | Alta |
| CD4 Posesión | Cada categoría "guarda" sus QRs y su historial; el usuario construye su propio sistema | Alta |
| CD5 Influencia social | Compartir QR de cobro con clientes | Post-MVP |
| CD6 Escasez | "Disponible por día" y cuenta regresiva de vigencia del QR | Media |
| CD8 Evitar pérdida | Alertas de sobre por agotarse y de QR por vencer | Media |
| CD7 Imprevisibilidad | Insights sorpresa (ej. "tu mes más ahorrador") | Baja |

**Principio de diseño:** priorizar los drives positivos (CD1-4) y usar los de presión (CD6-8) con moderación, para no generar ansiedad financiera.

## 🧱 Navegación principal

| Pestaña | Contenido |
|---|---|
| **Inicio** | Saludo según la hora local, balance del mes, sobres, QRs por vencer y movimientos recientes |
| **Movimientos** | Calendario mensual de consulta, lista diaria y filtros por tipo/categoría |
| **QR** | Álbum de QRs filtrable por banco y categoría |
| **Plan** | Sobres, categorías, plantillas y espacio reservado para Bancos |

En móvil, las cuatro pestañas se muestran en la navegación inferior y el botón central `+` abre el registro de movimientos. La campana permanece en la cabecera; por ahora muestra un aviso informativo y no programa notificaciones.

## 🎨 Identidad visual

La referencia de diseño es [`figma/AsistenteDeFlujoDeCaja/`](./figma/AsistenteDeFlujoDeCaja/). Flutter comparte sus tokens visuales principales:

| Uso | Valor |
|---|---|
| Fondo | `#F7F8F4` |
| Superficies y tarjetas | `#FFFFFF` |
| Texto principal | `#1E2B23` |
| Texto secundario | `#526156` |
| Bordes | `#E3E9E1` |
| Verde bosque / acción principal | `#203B2C` |
| Verde hoja / ingresos | `#286343` |
| Lima de acento | `#CBF180` |
| Egresos / pérdida | `#A03937` |

La tipografía de interfaz es **Plus Jakarta Sans** y los importes y datos tabulares usan **JetBrains Mono**. Las superficies usan bordes suaves, radios amplios y sombras discretas; el verde lima se reserva para resaltar estados y acciones, no para grandes bloques de texto.

## 🧭 Flujos implementados en Flutter

- **Inicio**: consultar el balance y su evolución, cambiar de mes, revisar sobres, gastos por categoría, QRs próximos a vencer y movimientos recientes.
- **Movimientos**: registrar, consultar, filtrar por tipo/categoría, editar y eliminar ingresos y egresos. El calendario es estático; la selección de días queda pendiente. El registro de ingresos conserva las asignaciones porcentuales como instantánea.
- **Plan**: consultar sobres; crear, editar y archivar categorías; gestionar sus QRs; crear, editar y eliminar plantillas cuya asignación no supera el 100%. La pestaña Bancos está reservada y marcada como pendiente.
- **QR**: consultar el álbum, filtrar por categoría o banco mediante listas desplegables, iniciar el alta desde la galería, revisar vigencia y abrir la imagen.

La carpeta Figma también presenta vistas y casos de uso que aún no están completos en la app. Se mantienen como referencia, no como funcionalidades disponibles: interacción y detalle diario del calendario, filtro bancario de movimientos, CRUD y catálogo de bancos, notificaciones locales, proyección diaria y semáforo de sobres, acciones múltiples y visor QR a pantalla completa, y análisis/insights generados con IA.

## 💱 Moneda

Los montos se registran y muestran actualmente en bolivianos (BOB), con el símbolo `Bs`. La app todavía no convierte monedas ni administra tipos de cambio.

## 🗂️ Módulo Categorías (CRUD)

Es la pieza central: de cada categoría cuelgan sus QRs, su porcentaje en las plantillas y su sobre.

- **Crear / editar**: nombre, tipo (ingreso o egreso), ícono y color.
- **Usa sobre**: solo las categorías de egreso participan en plantillas y sobres.
- **Cierre de mes**: cada categoría decide si su saldo sobrante se **reinicia** (por defecto) o se **arrastra** al mes siguiente.
- **Archivar en lugar de eliminar** si la categoría ya tiene transacciones, para no perder el historial.
- **Predefinidas** editables: Salud, Educación, Ahorro, Diversión, Viajes, Emergencias y Caja chica, además de las categorías existentes.
- Cada categoría puede tener **uno o varios QRs** (por ejemplo, uno por banco). En ingresos sirve para cobrar (ej. "Ventas") y en egresos para pagar (ej. "Educación"). Los QRs se administran desde la categoría, no desde una transacción.

## 💼 Módulo Plan: plantillas y sobres

**Plantilla de distribución**: conjunto de categorías de egreso con un porcentaje cada una (ej. Necesidades 50%, Diversión 20%, Ahorro 20%, Inversión 10%). Es personalizable y se pueden guardar varias. La suma no puede superar el 100%; el resto queda "sin asignar".

**Sobres (presupuesto virtual)**
- Al registrar un ingreso, la app pregunta si se reparte con una plantilla, con otra o si queda libre.
- El reparto genera una **asignación** por categoría. No crea transacciones reales y queda guardada como instantánea en ese ingreso, por lo que editar una plantilla no modifica el historial.
- **Ingresos extra**: se pueden repartir con la misma plantilla o con otra; las asignaciones del mes se acumulan.
- **Disponible de una categoría** = arrastre + asignaciones del mes − egresos del mes en esa categoría.
- **Descuento automático**: al registrar un egreso, el disponible baja solo. Ejemplo: sacas 20 Bs para un helado en "Caja chica" y su saldo se reduce al instante.
- **Gasto mayor al sobre**: se permite, el saldo queda en negativo y se marca en rojo.
- **Cierre de mes**: según la configuración de cada categoría, el saldo se reinicia o se arrastra (un saldo negativo también se arrastra si la categoría arrastra).
- En Inicio se muestran los montos asignados, gastados, disponibles y el porcentaje efectivo del ingreso mensual asignado a cada sobre.

**Indicadores por sobre**
- Asignado, gastado y disponible, con barra de progreso.
- **Disponible por día** = disponible / días restantes del mes.
- **Proyección de fin de mes** = ritmo de gasto diario × días del mes.

## 🚦 Semáforo y alertas

Estas vistas y notificaciones son parte del diseño futuro; todavía no se ofrecen como alertas activas en Flutter.

| Estado | Criterio inicial |
|---|---|
| 🟢 Holgado | Gastado < 50% y la proyección no supera lo asignado |
| 🟡 Atención | Gastado entre 50% y 75%, o proyección cercana al límite |
| 🟠 Crítico | Gastado entre 75% y 100%, o proyección que supera lo asignado |
| 🔴 Agotado / excedido | Disponible ≤ 0 |

**Alertas (notificaciones locales)**
- **Principal, por proyección**: "A este ritmo, tu sobre de Diversión se agota el día 18".
- **Complementaria, por porcentaje fijo**: al llegar a 75%, 90% y 100%.
- Para evitar falsas alarmas, la proyección se activa después de unos días de datos del mes.
- Umbrales y activación ajustables por categoría.

## 🔳 Módulo QR

- **Álbum** de tarjetas con alias, categoría, banco opcional y vigencia opcional; los filtros actuales son listas desplegables para banco y categoría.
- **Anillo de estado**: 🟢 vigente · 🟡 por vencer · 🔴 vencido.
- **Selección múltiple** con pulsación larga (estilo Google Photos): renovar fecha, archivar, mover de categoría o eliminar en lote.
- **Visor a pantalla completa** con brillo al máximo.
- **Acceso contextual**: administración y consulta de QRs desde su categoría; los movimientos no guardan ni duplican imágenes QR.
- Fecha de expiración opcional (algunos QRs, como el de cobro de tu negocio, no vencen). Los QRs adjuntos a movimientos en versiones anteriores se migran a la categoría correspondiente.
- Notificación local antes del vencimiento (7 días por defecto, configurable).

## 📅 Calendario de Movimientos

- La vista mensual de consulta ya muestra indicadores por día (verde ingreso, rojo egreso).
- **Pendiente**: permitir tocar un día para ver sus movimientos.
- Filtros disponibles: tipo y categoría. El filtro por banco depende del catálogo y de asociar bancos a los movimientos.

## 🏦 Futuro: bancos

- Catálogo precargado de bancos bolivianos, con color propio.
- El usuario puede agregar bancos personalizados (billeteras, cooperativas, etc.).
- Los QRs ya admiten un nombre de banco opcional; el catálogo y la asociación bancaria de movimientos están pendientes.

## 🚀 Funcionalidades del MVP

**Categorías y bancos**
- [x] CRUD de categorías (nombre, tipo, ícono, color, usa sobre, modo de cierre)
- [x] Categorías predefinidas, incluida "Caja chica"
- [ ] Catálogo de bancos + bancos personalizados (pestaña reservada en Plan)

**Transacciones y movimientos**
- [x] Registro de ingresos y egresos con monto, fecha, categoría y descripción
- [x] Edición y eliminación de transacciones
- [x] Calendario mensual estático y filtros por tipo/categoría
- [ ] Selección de día y filtro bancario
- [ ] Resumen mensual y comparación básica entre meses

**Plan: plantillas y sobres**
- [x] CRUD de plantillas de distribución por porcentajes
- [x] Reparto de ingresos (incluidos extras) en sobres
- [x] Saldo disponible por categoría con descuento automático
- [ ] Disponible por día y proyección de fin de mes
- [ ] Semáforo

**QR**
- [x] QRs asociados a categorías, con imagen, alias, banco y vigencia opcionales
- [x] Galería con filtros por categoría y banco, detalle y estado de vigencia
- [ ] Selección múltiple, renovación en lote y visor a pantalla completa
- [ ] Notificaciones locales antes del vencimiento

**Futuro**
- [ ] Insights y análisis generados con IA
- [ ] Catálogo de bancos y bancos personalizados

## 🤖 Instrucciones para agentes de IA

Las reglas de arquitectura y desarrollo para asistentes de IA están en [AGENTS.md](./AGENTS.md).

## 🚀 Publicar en Google Play (canal interno)

El workflow [deploy-playstore.yml](./.github/workflows/deploy-playstore.yml) compila y sube un Android App Bundle al canal `internal` cuando se publica un tag que comienza con `v`.

### Configuración inicial

En **Settings → Secrets and variables → Actions** del repositorio, crea estos *repository secrets*:

- `ANDROID_KEYSTORE_BASE64`: keystore de firma codificado en Base64.
- `KEY_ALIAS`: alias de la clave dentro del keystore.
- `KEY_PASSWORD`: contraseña de la clave.
- `KEYSTORE_PASSWORD`: contraseña del keystore.
- `PLAY_SERVICE_ACCOUNT_BASE64`: JSON de una cuenta de servicio de Google Play codificado en Base64.

La cuenta de servicio debe tener acceso a la app en Play Console y permisos para administrar releases en el canal interno. El `applicationId` publicado es `com.lgnasolutions.kabal`.

Para codificar los dos archivos localmente en macOS sin imprimir el resultado en pantalla:

```sh
base64 -i /ruta/segura/upload-keystore.jks | tr -d '\n' | gh secret set ANDROID_KEYSTORE_BASE64
base64 -i /ruta/segura/service-account.json | tr -d '\n' | gh secret set PLAY_SERVICE_ACCOUNT_BASE64
```

`gh` debe estar autenticado en el repositorio correcto. Configura los otros tres secrets desde la interfaz de GitHub o con `gh secret set`. No agregues el keystore, el JSON de servicio ni `android/key.properties` al repositorio.

### Ejecutar un release

1. Actualiza `version` en `pubspec.yaml`. El número de build después de `+` debe ser mayor que el último publicado en Play Console.
2. Confirma y sube el cambio a la rama que quieras publicar.
3. Crea y sube un tag con prefijo `v`, por ejemplo:

   ```sh
   git tag v1.0.2
   git push origin v1.0.2
   ```

El tag dispara **Actions → Deploy Flutter to Google Play**. Al finalizar, el bundle queda cargado en el canal interno para su revisión y distribución de prueba.