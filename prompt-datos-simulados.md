## :robot: Prompt Chat GPT
Para mi análisis de Eficiencia en el Uso del Agua, necesitaba los siguientes datos:
- Producción de lechuga (data-raw-lettuce).
- Consumo de agua de las lechugas (data-raw-pool).
- Datos ambientales de invernadero (data-raw-hobo-inside y data-raw-hobo-outside)

### :leafy_green: data-raw-lettuce
Como base, partí con una planilla excel donde yo asigné las columnas y la base de los datos de identificación:

| Variable | Significado | Tipo | Valores admitidos |
|---|---|---|---|
| # | ID de cada entrada, en número | Entero | 1-1792, sin duplicados (sin NA)|
| id | ID de cada entrada, en letras | Texto | a-bpx, sin duplicados (sin NA)|
| pool | Número de la piscina de producción | Entero | 1-8 (sin NA)|
| season | Temporada de producción | Categórica | winter - summer (sin NA)|
| treatment | Tratamiento ambiental del invernadero | Entero | 1 y 2 (sin NA)|
| rep | Repetición por tratamiento y temporada | Entero | 1 y 2 (sin NA)|
| date-dat | Día después de trasplante | Entero | 1-28 (sin NA)|
| date-week | Semana de producción | Entero | 1-4 (sin NA)|
| date-calendar | Fecha de cada dato | Fecha formato ISO | Desde 1 mayo 2026 a 28 febrero 2027 (sin NA)|
| lettuce-number-id | ID de cada planta. Indica season-pool.datedat-treatment-rep | Texto | Ej: inv-1.1-T1R1 (sin NA)|
| fresh-weight_root_g | Peso fresco raíz, en gramos | Numérica | >0 (sin NA)|
| dry-weight_root_g | Peso seco raíz, en gramos | Numérica | >0 (sin NA)|
| fresh-weight_leaves_g | Peso fresco hojas, en gramos | Numérica | >0 (sin NA)|
| dry-weight_leaves_g | Peso seco hojas, en gramos | Numérica | >0 (sin NA)|
| leaf-area_leaves_cm2 | Área de las hojas, en cm² | Numérica | >0 (sin NA)|
| A_leaves_umol-m2-s1 | Fotosíntesis neta, en µmol CO₂ m⁻² s⁻¹ | Numérica | >0 (sin NA)|
| E_leaves_umol-m2-s1 | Transpiración, en µmol H₂O m⁻² s⁻¹ | Numérica | >0 (sin NA)|
| gs_leaves_umol-m2-s1 | Conductancia estomática, en µmol H₂O m⁻² s⁻¹ | Numérica | >0 (sin NA)|

**Para los datos "Indicado en el prompt", esto fue lo indicado a Chat GPT:**

*Necesito que puedas crear datos ficticios en una planilla Excel. Para crear los datos del treatment 1, toma de referencia este Excel y en la hoja "lettuce" necesito que hagas lo siguiente:*

*-Para la **columna "ID"**, completa las letras correspondientes para el total de entrada de datos.*

*-Rellena los datos de peso fresco, peso seco, área foliar, A, E, gs en base a lo siguiente:*

   *-Los datos están agrupados para las piscinas o "pool" de la 1 a la 8. Cada piscina tiene 28 datos, 1 por cada día calendario. El orden de los datos va desde la piscina 1, temporada invierno, tratamiento 1 y repetición 1 con sus 28 días para luego seguir con las piscinas desde la 2 a la 8. Posteriormente, sigue con la temporada invierno, tratamiento 1 y repetición 2, luego tratamiento 2, repetición 1 y tratamiento 2 rep 2; luego temporada verano, tratamiento 1, repetición 1, temporada verano, tratamiento 1, repetición 2, temporada verano, tratamiento 2, rep 1 y finalmente temporada verano, tratamiento 2, rep 2.*

  *-Para rellenar la columna de **fresh-weight_leaves_g**, este valor va progresivamente aumentando desde el día 1 hasta el 28. El mínimo valor que podemos obtener de las lechugas en el día 1 va en 15,02 g y el máximo en el día 28 llega a 158,89 g en invierno y 236,68 en verano.*

*-Para rellenar la columna de **dry-weight_leaves_g**, este valor va progresivamente aumentando desde el día 1 hasta el 28. El mínimo valor que podemos obtener de las lechugas en el día 1 va en 0,71 g y el máximo en el día 28 llega a 7,13 g en invierno y 10,29 en verano.*

  *-Para rellenar la columna de **leaf-area_leaves_cm2**, este valor va progresivamente aumentando desde el día 1 hasta el 28. El mínimo valor que podemos obtener de las lechugas en el día 1 va en 0,08 g y el máximo en el día 28 llega a 210,34 g en invierno y 245,81 en verano.*

*Luego, agrega los datos para:*

*-**fresh-weight_root_g**: el valor mínimo es 2,34 en invierno y 3,98 en verano; el valor máximo es 20,6 en invierno y 25,89 en verano.*

*-**dry-weight_root_g**: el valor mínimo es 0,08 en invierno y 0,16 en verano; el valor máximo es 0,9 en invierno y 1,22 en verano.*

*-Los valores de **A, E y gs** por favor asignalos tú según valores típicos de crecimiento para lechuga, considerando, además de la diferencia entre tratamientos, que en invierno los valores sean menores que en verano.*

*Necesito que crees los datos para el tratamiento 2 considerando los valores que ya existen para el tratamiento 1, pero ahora con que existan diferencias entre el T1 y el T2 de entre un 25 y un 40%, obteniendo mayores diferencias en verano. Considera que T2>T1*

*Además, agrega diferencias entre las repeticiones para poder realizar barras de error. Las diferencias pueden ir entre un 1-35% y son aleatorias en su magnitud, no habiendo una relación de mayor/menor establecida como en el caso de los tratamientos.*

*Por último, introduce algunos errores aleatorios a los datos de las mesas. Los errores se deberán a que el dato se saldrá de rango para los valores normales de una lechuga en al menos una cifra (por ejemplo, en vez de 20 gramos en una raíz, que diga 200, en vez de 200 de peso fresco de hojas, que diga 2000, etc).*

### :droplet: data-raw-pool
La base de los datos identificatorios siguió la misma lógica de la planilla data-raw-lechugas, solo con nuevos datos que eran exclusivos para el agua.

| Variable | Significado | Tipo | Valores admitidos |
|---|---|---|---|
| # | ID de cada entrada, en número | Entero | 1-1792, sin duplicados (sin NA)|
| id | ID de cada entrada, en letras | Texto | a-bpx, sin duplicados (sin NA)|
| pool | Número de la piscina de producción | Entero | 1-8 (sin NA)|
| season | Temporada de producción | Categórica | winter - summer (sin NA)|
| treatment | Tratamiento ambiental del invernadero | Entero | 1 y 2 (sin NA)|
| rep | Repetición por tratamiento y temporada | Entero | 1 y 2 (sin NA)|
| date-dat | Día después de trasplante | Entero | 1-28 (sin NA)|
| date-week | Semana de producción | Entero | 1-4 (sin NA)|
| date-calendar | Fecha de cada dato | Fecha formato ISO | Desde 1 mayo 2026 a 28 febrero 2027 (sin NA)|
| total-plants_pool_n | Total de lechugas disponibles en la mesa para cada fecha | Entero | 15-42 (sin NA) |
| ns-volume_pool_l | Volumen de agua disponible en la mesa, en litros | Numérico | <= 180 (sin NA) |
| ph_pool_no-unit | pH de la solución nutritiva | Numérico | 1-14 (sin NA) |
| ce_pool_ds-m | Conductividad eléctrica de la solución nutritiva, en dS m⁻² | Numérico | >= 0 (sin NA) |

- Se debe considerar que se asumió que por cada día se cosechaba una lechuga de cada mesa, por lo que se agregó la columna "total-plants_pool_n" que identifica cuántas lechugas van quedando con el paso de los días. Cada mesa iniciaba con 42 lechugas y luego de 28 días de producción terminaba con 15 plantas.

- Para **ns-volume_pool_l** se consideró que se partía con un volumen inicial de agua el que va disminuyendo con el paso de los días y no hay rellenos entremedio de la producción, solo al inicio de cada ciclo.

**Para los datos "Indicado en el prompt", esto fue lo indicado a Chat GPT:**

*Para la hoja "water" necesito que crees los siguientes datos para estas columnas:*

*-Columna **ns-volume_pool_l**:*

  *-El consumo de agua debe aumentar progresivamente desde el día 1 hasta el día 28, siguiendo el crecimiento de las lechugas indicado en la hoja "lettuce", creada anteriormente.*

  *-Los valores deben presentar variabilidad diaria y entre piscinas, evitando patrones perfectamente lineales.*

  *-El consumo de agua debe ser mayor durante el verano que durante el invierno, debido a las mayores demandas evaporativas.*

  *-El día date-dat 1 debe partir con valores alrededor de 150, mientras que el día date-dat 28 debe terminar con valores alrededor de 28. Considera dos decimales.*

***Diferencias entre tratamientos:***

*-Considera diferencias en el consumo de agua entre T1 y T2.*

*-Los valores deben ser coherentes con las diferencias de crecimiento y biomasa existentes entre ambos tratamientos.*

*-Las diferencias deben considerar las condiciones de cada temporada.*

*-El consumo acumulado de agua debe aumentar durante todo el período de crecimiento.*

*-Debe existir variabilidad entre piscinas y repeticiones.*

*Introduce algunos errores aleatorios a los datos de las mesas. En el caso del volumen, los errores se deberán a que el dato se saldrá de rango en al menos una cifra (por ejemplo, en vez de 20 litros, que diga 200). En el pH, el error pueden ser valores negativos o sobre 14. y en el Ce, la existencia de números negativos o por sobre 100.*

*Como resultado, entrega una nueva planilla Excel con los datos completos de consumo diario de agua, manteniendo la estructura original.*


### :house_with_garden: data-raw-hobo-inside y data-raw-hobo-outside

Como base, las columnas de la planilla excel son las siguientes (los datos cambiaron a hobo_in o hobo_out dependiendo de si los datos meteorológicos son medidos dentro o fuera del invernadero):

| Variable | Significado | Tipo | Valores admitidos|
|---|---|---|---|
| id | ID de cada entrada | Entero | 1 - 43776, sin duplicados (sin NA) |
| date_hobo-in_iso / date_hobo-out_iso| Fecha de cada dato | Fecha formato ISO | Desde mayo 2026 a febrero 2027 (sin NA) |
| time_hobo-in_hhmmss / time_hobo-out_hhmmss| Hora de cada dato | Hora en formato HHmmss | 00:00:00 a 23:50:00, cada 10 minutos (sin NA) |
| radiation_hobo-in_umol-m2-s1 / radiation_hobo-out_umol-m2-s1 | Dato de sensor de radiación PAR, en µmol m⁻² s⁻¹| Numérica | 0 - 2200 (sin NA) |
| temperature_hobo-in_c / temperature_hobo-out_c | Dato de sensor de temperatura, en °C| Numérica | 0 - 50 (sin NA) |
| hr_hobo-in_% / hr_hobo-out_% | Dato de sensor de humedad relativa, en % | Numérica | 1 - 100 (sin NA) |

**Para los datos "Indicado en el prompt", esto fue lo indicado a Chat GPT:**

*Tomando como referencia este Excel, necesito que generes datos ambientales ficticios para las hojas "envir-inside" y "envir-outside", considerando lo siguiente:*


***1. Organización de los datos***

*-Los registros deben generarse cada 10 minutos.*

*-Fecha de inicio: 1-may-26.*

*-Fecha de término: 28-feb-27.*

*-Mantén el formato de fecha 2026-05-01.*

*-Las mediciones deben cubrir las 24 horas del día.*



***2. Datos ambientales dentro del invernadero (envir-inside)***


***Radiación solar:***

*-Durante la noche, la radiación debe mantenerse en 1,2 µmol m⁻² s⁻¹.*

*-En invierno, considera horario nocturno entre las 18:00 y las 09:00.*

*-En verano, considera horario nocturno entre las 19:40 y las 08:00.*

*-Durante el día, la radiación debe aumentar progresivamente durante la mañana, alcanzar sus valores máximos alrededor del mediodía y disminuir durante la tarde.*

*-Los valores deben presentar diferencias estacionales, con mayor radiación en verano que en invierno.*

*-Incorpora fluctuaciones naturales asociadas a nubosidad y eventos de niebla.*


***Temperatura:***

*-Genera variaciones diarias y estacionales coherentes con las condiciones de un invernadero ubicado en Iquique.*

*-La temperatura debe aumentar durante la mañana, alcanzar valores máximos durante la tarde y disminuir durante la noche.*

*-Considera temperaturas generalmente mayores en verano que en invierno.*

*-Evita patrones perfectamente repetitivos entre días.*


***Humedad relativa***

*-Los valores deben mantenerse entre 35,8 y 99,99%.*

*-La humedad relativa debe presentar una relación generalmente inversa con la temperatura.*

*-Considera mayores valores durante la noche y madrugada.*

*-Incorpora eventos de niebla o nubosidad costera, durante los cuales la humedad relativa puede aproximarse al 99,99%.*



***3. Datos ambientales fuera del invernadero (envir-outside)***

*-Los datos exteriores deben estar relacionados con los registros interiores, manteniendo coherencia temporal entre ambas hojas.*


***Radiación solar***

*-Durante la noche, la radiación debe mantenerse en 0,6 µmol m⁻² s⁻¹.*

*-El valor máximo permitido es 1236,8 µmol m⁻² s⁻¹.*

*-Considera variaciones diarias y estacionales.*

*-Incorpora reducciones de radiación asociadas a nubosidad y niebla.*


***Temperatura***

*-Los valores deben representar condiciones ambientales exteriores de Iquique.*

*-Mantén una variación diaria coherente con los ciclos de radiación solar.*

*-Considera las diferencias de temperatura entre el interior y el exterior del invernadero.*


***Humedad relativa***

*-Los valores deben mantenerse entre 31,8 y 99,99%.*

*-Durante los eventos de niebla, la humedad relativa debe alcanzar exactamente 99,99%.*

*-Considera valores generalmente mayores durante la noche y madrugada.*



***4. Coherencia de los datos***

*-Los datos deben representar condiciones ambientales plausibles de una zona costera árida.*

*-Debe existir variabilidad entre días, semanas y meses.*

*-Evita curvas perfectamente simétricas o patrones artificialmente repetitivos.*

*-Los eventos de niebla deben afectar de manera coherente la radiación solar, la temperatura y la humedad relativa.*

*-Los registros interiores y exteriores deben corresponder a las mismas fechas y horas.*



***5. Entrega de los datos***

*Debido al gran número de registros, genera una planilla Excel por mes, comenzando con mayo de 2026 y terminando con febrero de 2027.*

*Cada planilla debe contener las hojas correspondientes a los datos interiores y exteriores, conservando los encabezados establecidos y la numeración consecutiva de los registros entre meses.*
