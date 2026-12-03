# wue-lettuce-atacama-desert

### Análisis exploratorio del efecto de dos ambientes de invernadero de bajo costo en la costa del desierto de Atacama sobre la Eficiencia del Uso del Agua (WUE) en lechugas producidas hidropónicamente con agua de niebla.

> ## :warning: DISCLAIMER :warning:
> ### :books: Sobre la creación de este repositorio
> Este repositorio corresponde al trabajo final del curso **AGP3141 - Visualización de Datos Ambientales** de la Facultad de Agronomía y Sistemas Naturales de la Pontificia Universidad Católica de Chile, impartido por la profesora **[Sara Acevedo](https://github.com/Saryace)**. El ayudante del curso fue **[Noman Ahmad](https://github.com/CodeByNoman)**.
> Lo que se muestra aquí es la idea preliminar de la tesis de doctorado de **Inés Vilches**.
>
> **Publico objetivo**: Este README está dirigido a cualquier persona de la comunidad científica que desee conocer más sobre la Eficiencia en el Uso del Agua aplicada a un contexto de producción hidropónica en zonas áridas. Se explican conceptos generales, fórmulas y razonamientos que son la base para los análisis de las figuras presentadas.
> 
>
> ### :robot: Sobre los datos de este repositorio
> Este repositorio contiene datos que no son reales.
> 
> Los datos contenidos en los documentos que inician como *"data-raw"* fueron **creados con inteligencia artificial**, específicamente con Chat GPT, para trabajar los contenidos del curso. 
>
> Los datos etiquetados como *"data-literature"* fueron obtenidos de **fuentes oficiales**, tales como documentos gubernamentales o papers de investigación.
>
> El prompt completo utilizado para la creación de los datos sintéticos, incluidos los nombres de las columnas y valores admitidos, se encuentra aquí: 
[Prompt simulación de datos](prompt-datos-simulados.md)
>
> El README, las figuras y los scripts están en español ya que la investigación se realizó en Chile, pero las carpetas, algunos conceptos (WUE, DLI) y la estructura general están en inglés para un entendimiento general abierto a investigadores internacionales en colaboración. 

# 1. Contexto y análisis del caso de estudio

## :book: Resumen
El Desierto de Atacama, si bien es el lugar más árido del planeta, cuenta con un recurso que podría cambiar la agricultura de esta zona: la niebla costera. 

A partir de los resultados del proyecto Fondecyt 13220028 (2023-2025), donde se identificó la factibilidad de realizar cultivos hidropónicos con agua de niebla en Iquique y Chañaral, se propone estudiar cómo cambios en el ambiente del invernadero pueden aumentar la Eficiencia en el Uso del Agua para producir en invernaderos localizados en la costa del Desierto de Atacama, donde confluyen condiciones de alta radiación y aridez. 

## :desert: ¿Por qué es importante producir en el desierto?

### *Problema principal*

Pongámonos en el siguiente escenario. 

Aprovechas una pequeña ventana de la universidad para ir a comprar una ensalada para tu almuerzo. Decides pasar desde el Campus San Joaquín al Jumbo, que está a dos estaciones de metro y te ofrece una gran variedad de dónde escoger. En el pasillo de las verduras ves una estantería repleta de lechugas, todas preciosas, pero una es notoriamente más pequeña que las demás e incluso se ve algo añeja. ¿Quién compraría esa lechuga, teniendo todas las demás disponibles? 

<p align="center">
  <img src="images/01-gondola-jumbo-santiago-.JPEG" width="45%" alt="gondola-lejos">
  <img src="images/02-gondola-jumbo-santiago2.JPEG" width="45%" alt="gondola-cerca">
</p>

Ahora te encuentras en Chañaral. No hay supermercado, por lo que para buscar tu lechuga debes ir la esquina donde "El Pino”, el caballero de las verduras, se para cada viernes junto a su camioneta con el pick-up abierto esperando a que escojas lo que quieres llevar de su selección. Ahora esa lechuga pequeña, notoriamente añeja y algo amarillenta es la mejor opción. El Pino te dice que es lo que quedó de su viaje a La Serena del lunes, después de haber vendido en Inca de Oro, Diego de Almagro y El Salado. Si quisieras otra cosa tendrías que ir al Unimarc que está en el pueblo vecino, Barquito, pero escuchaste que por un accidente en la ruta 5 no llegó la carga de la semana. 

Esta es la realidad de muchas localidades del Desierto de Atacama. Las condiciones de extrema aridez no permiten el florecimiento de una agricultura local que abastezca al 7% de la población de Chile que vive allí. Así, los alimentos deben viajar desde otras localidades, pasando largas horas arriba de un camión antes de arribar a los consumidores. La fragilidad del sistema queda reflejada en la alta inseguridad alimentaria que sufre esta zona, en promedio 20,5%, a pesar de albergar las regiones de mayores ingresos dedicadas a la producción de cobre (Yáñez et al. 2023). 

### *Antecedentes*

Existe una fuente de agua que no ha sido considerada hasta el momento. El agua de niebla, o camanchaca, inunda por las noches la costa del desierto más árido del mundo, dejando tras su paso litros de agua que son posibles de capturar con el invento chileno donado a la UNESCO, el atrapanieblas. 

<table>
    </td>
    <td width="50%">
      <img src="images/07-niebla-patache.JPEG"
           alt="Niebla en Alto Patache"
           width="100%">
      </td>
    <td width="50%">
      <img src="images/04-atrapanieblas-chañaral.JPEG"
           alt="Atrapanieblas en Chañaral"
           width="100%">
    </td>
  </tr>
</table>


El proyecto Fondecyt 13220028, realizado entre 2023 y 2025, demostró que esta agua tiene condiciones de calidad aptas para la producción hidropónica (Albornoz et al., 2024). Gracias a este proyecto fue posible producir lechugas hidropónicas en invernaderos de bajo costo ubicados en dos localidades de la costa del Desierto de Atacama: Alto Patache, 70 km al sur de Iquique, y Falda Verde, Chañaral. Desde trasplante a cosecha, las lechugas requirieron tan solo 3 L de agua por planta, bastante menos si comparamos con producciones en suelo de la zona central, donde esta cifra se mueve alrededor de los 100 L por planta por ciclo productivo. 

Las siguientes fotografías muestran cómo funciona el invernadero y cómo se veía la producción en su interior:

<table>
    </td>
    <td width="60%">
      <img src="images/08-funcionamiento-invernadero.jpg"
           alt="Diagrama funcionamiento invernadero"
           width="100%">
      </td>
    <td width="40%">
      <img src="images/09-invernadero-chañaral.JPEG"
           alt="Foto interior invernadero Chañaral"
           width="100%">
    </td>
  </tr>
</table>


Los sitios de estudio del Fondecyt 13220028 y la cantidad de agua captada a partir de la niebla en dichas localidades se presenta en las siguientes imágenes. La cantidad de agua captada se mide en litros por m² de malla de atrapaniebla. 
El mapa de las localidades y los datos de captura de agua de niebla se obtuvo de Albornoz et al. (2023). 

<h3 align="center">Ubicación invernaderos del estudio y captación diaria de agua de niebla por localidad</h3>

<table>
    </td>
    <td width="35%">
      <img src="plot/01-mapa-lugares-estudio.png"
           alt="Mapa localidades invernadero de agua de niebla"
           width="100%">
      </td>
    <td width="65%">
      <img src="plot/02-grafico-niebla-comparativo.png"
           alt="Captación de agua de niebla"
           width="100%">
    </td>
  </tr>
</table>

Considerando estos antecedentes, tenemos una fuente de agua que, si bien no llevará a reemplazar el sistema productivo actual, sí puede ayudar a complementarlo para fortalecer la seguridad alimentaria de la zona.

### *Qué busca esta investigación*

Busca aumentar la Eficiencia del Uso del Agua (WUE en inglés) en producciones de lechugas hidropónicas bajo un invernadero localizado en la costa de Tarapacá mediante la manipulación de su clima interior (temperatura, humedad y radiación). Se evaluará qué condiciones ambientales, tanto en invierno como en verano, son las que conducen a una mayor producción de gramos de biomasa por litro de agua bajo las condiciones ambientales de extrema aridez del desierto de Atacama. 

## :question: Preguntas exploratorias
1. ¿Qué tratamiento modifica el ambiente al interior del invernadero hacia una situación favorable para aumentar la Eficiencia del Uso del Agua y de qué forma?
2. ¿Qué ambiente permite producir la mayor cantidad de gramos por litro de agua de lechuga hidropónica a los 28 días después de trasplante?
3. El ambiente donde se produce la mayor Eficiencia del Uso del Agua gravimétrica a los 28 días después de trasplante, ¿es el mismo donde se produce la mayor Eficiencia del Uso del Agua fisiológica?
  

## ⚙️ Metodología del estudio (resumen)

El experimento se realizó en un invernadero de policarbonato celular color cristal ubicado en la **Estación Atacama** de la Pontificia Universidad Católica de Chile, a 70 km al sur de Iquique, región de Tarapacá, en la localidad de **Alto Patache**. Tiene una clasificación de clima Koppen BWh, desierto cálido (Beck et al., 2018). 

La producción se realizó en mesas hidropónicas con el siguiente detalle:

- Especie: Lechuga (*Lactuca sativa*) del tipo Española cv. Fabietto (Rijk Zwaan)
- Mesas hidropónicas: 8, cada una de capacidad menor a 180 L.
- Plantas por mesa: 42
- Plantas medidas: 28 por mesa (se cosecha una por día)
- Largo del ciclo de cultivo: 28 días
- Solución nutritiva: Solución Hoagland al 50% como base nutricional aplicada al agua de niebla


Las mesas se rellenaron con solución nutritiva solo al inicio del ciclo del cultivo, obteniendo un consumo progresivo a lo largo de los días. 

Los tratamientos se realizaron en diferentes **periodos temporales consecutivos**. En el cuadro de abajo se detallan los tratamientos, temporadas, meses de producción y la modificación realizada en el manejo del invernadero para cada tratamiento. 

El resto de las condiciones del cultivo se mantuvieron iguales: nutrición, tratamientos fitosanitarios, oxigenación del agua, mantención del pH y la conductividad eléctrica.

<div align="center">

| Tratamientos | Temporadas | Modificación pasiva | Meses | 
|---|---|---|---|
| T1  | invierno | pintura de techo + apertura de 2 ventanas laterales | mayo y junio 2026 | 
| T2  | invierno | malla sombreadora + apertura de 4 ventanas laterales | julio y agosto 2026 | 
| Periodo sin tratamientos  | -- | -- |septiembre y octubre 2026 | 
| T1  | verano | pintura de techo + apertura de 2 ventanas laterales  | noviembre y diciembre 2026 | 
| T2  | verano | malla sombreadora + apertura de 4 ventanas laterales | enero y febrero 2027 | 

</div>

## :microscope: Resultados

***1.¿Qué tratamiento modifica el ambiente al interior del invernadero hacia una situación favorable para aumentar la Eficiencia del Uso del Agua y de qué forma?***

Analizaremos el ambiente de invernadero al que estuvieron expuestas las plantas considerando temperatura, humedad relativa, radiación PAR y horas de luz a partir del **DPV o Déficit de Presión de Vapor** (que depende de la tempratura y la humedad relativa) y de la **Daily Light Integral o DLI** (que se construye con la intensidad de la radiación fotosintéticamente activa y las horas de luz). Debemos tener en cuenta que, de forma general, la **Eficiencia en el Uso del Agua (WUE)** se refiere a la cantidad de biomasa producida por litro de agua. Una mayor WUE puede deberse a un aumento en la biomasa producida o a una reducción en la cantidad de agua utilizada para la misma cantidad de biomasa.

### :thermometer: Ambiente de invernadero: DPV

El déficit de presión de vapor (DPV) nos indica qué tan demandante de agua se encuentra una atmósfera, provocando mayor transpiración en las plantas a medida que aumenta el déficit. Este índice depende de la temperatura y la humedad relativa. Según la literatura, un DPV muy alto puede disminuir la Eficiencia en el Uso del Agua.

Para analizar cómo los tratamientos dentro del invernadero afectaron el valor del DPV, partimos comparando el valor del DPV al exterior y al interior del invernadero en Alto Patache:

<h3 align="center">Déficit de Presión de Vapor invernadero Alto Patache</h3>
<table>
    </td>
    <td width="35%">
      <img src="plot/04-heatmap-dpv-comparativo.png"
           alt="Heatmap DPV fuera del invernadero"
           width="100%">
    </td>
  </tr>
</table>

Visualmente, observamos que el T1 en verano al interior del invernadero muestra la mayor demanda evaporativa de las 4 combinaciones temporada-tratamiento, especialmente en las horas centrales del día. Al revisar los datos, vemos que en todos los meses el DPV promedio mensual fue mayor al interior del invernadero respecto al exterior. Al interior del invernadero, el DPV llega a valores de 5,45 kPa, mientras que en el exterior el máximo no sobrepasa los 2,79 kPa en las horas de más calor. La mayor diferencia porcentual entre el DPV al interior del invernadero respecto al exterior se da en diciembre (54.7%), mientras que la menor diferencia es en julio (12.6%).

Como nuestro experimento se realizó en distintos momentos temporales, el mapa de calor nos permite observar en qué periodos la demanda evaporativa fue mayor, pero no permite distinguir por sí solo el efecto de los tratamientos sobre el DPV. Debido a que los tratamientos modifican el ambiente del invernadero de una forma pasiva, el DPV interior depende tanto de las condiciones ambientales exteriores como del tratamiento ambiental aplicado. Así, para comparar el comportamiento de cada tratamiento por sobre el DPV interior frente a las variaciones del DPV exterior, realizamos regresiones lineales entre los valores de DPV interior y exterior del invernadero:

<h3 align="center">Regresión lineal entre el DPV del interior y exterior del invernadero</h3>

<p align="center">
  <img src="plot/05-regresion-dpv.png"
       alt="Regresión DPV invernadero"
       width="90%">
</p>

Podemos observar que las diferencias entre tratamientos son más evidentes durante el verano. En verano, el tratamiento 1 presenta una tasa de incremento del DPV interior mayor respecto al tratamiento 2. En cambio, el tratamiento 2 muestra una relación más estable tanto en invierno como en verano, con valores de pendiente similares en ambos periodos. 

Así, se sugiere que el tratamiento 2 ayudaría a mantener un ambiente con una menor demanda evaporativa al interior del invernadero, particularmente en verano y con condiciones de mayor DPV exterior.

### :sunny: Ambiente de invernadero: DLI
Para complementar el análisis de DPV, que nos habla de la demanda atmosférica, incorporamos el análisis de DLI, que nos habla del potencial de producción de biomasa.

El Daily Light Integral (DLI) nos indica la cantidad total de fotones fotosintéticamente activos recibidos por unidad de superficie durante un día (mol m⁻² día⁻¹). Esta variable integra la intensidad lumínica y la duración de la exposición a la luz. Al analizarlo, podemos comparar la disponibilidad de radiación al interior del invernadero entre temporadas y tratamientos y evaluar el potencial de producción de biomasa asociado a estas condiciones. En nuestro estudio, los valores de DLI observados al interior del invernadero fueron los siguientes:

<h3 align="center">Daily Light Integral al interior del invernadero</h3>

<p align="center">
  <img src="plot/06-boxplot-dli-inside.png"
       alt="Boxplot DLI interior del invernadero"
       width="70%">
</p>

A partir de esta figura, es posible observar que durante el invierno las plantas bajo el T1 estuvieron expuestas a una mayor disponibilidad diaria de luz que aquellas bajo T2 en la misma temporada, con valores promedio de DLI de 8,13 y 6,51 mol m⁻² día⁻¹, respectivamente. En verano la situación fue contraria, con promedios de 17,8 y 19,8 mol m⁻² día⁻¹ para T1 y T2. Tanto en Invierno-T1 como en Verano-T2, los casos con mayor DLI, la distribución de los valores fue mayor. Llama la atención presencia de un grupo de días en Verano-T1 con valores de DLI considerablemente inferiores al resto, posiblemente asociado a la presencia de niebla de la zona.

Al considerar en conjunto los resultados de DPV y DLI, podemos observar que durante el verano el T2 presentó condiciones potencialmente favorables para una alta Eficiencia en el Uso del Agua, al combinar una menor demanda evaporativa con una mayor disponibilidad diaria de luz. Sin embargo, dado que los tratamientos se realizaron en distintos períodos temporales, estas diferencias no pueden atribuirse exclusivamente al efecto del tratamiento. Será necesario analizar el crecimiento de las plantas y su consumo de agua para determinar si estas condiciones ambientales se traducen en una mayor Eficiencia en el Uso del Agua.

### Respuesta a pregunta exploratoria:

A partir de los datos obtenidos, podemos inclinarnos hacia el tratamiento 2 como el ambiente que produce una situación más favorable para una mayor Eficiencia en el Uso del Agua. Esta diferencia es especialmente notoria durante el verano, donde el tratamiento 2 presenta una condición de menor Déficit de Presión de Vapor promedio y mayor Integral Diaria de Luz, favoreciendo tanto una menor demanda evaporativa de la atmósfera como un mayor potencial de producción de biomasa respecto al tratamiento 1. En invierno, si bien no se observa una gran diferencia entre tratamientos respecto al DPV, este índice es levemente menor para el tratamiento 2, mientras que la disponibilidad de radiación fotosintéticamente activa es mayor en el tratamiento 1, reflejada en un mayor DLI. Por lo tanto, durante esta temporada no se observa una combinación de ambas variables ambientales igualmente favorable para el tratamiento 2 como la observada durante el verano.

Estas condiciones ambientales sugieren un mayor potencial para alcanzar una mayor Eficiencia en el Uso del Agua bajo el tratamiento 2, particularmente durante el verano, lo que deberá contrastarse con los resultados de producción de biomasa, consumo de agua y respuesta fisiológica de las plantas.

### :droplet: Eficiencia del Uso del Agua a los 28 días de trasplante

***2.¿Qué ambiente permite producir la mayor cantidad de gramos por litro de agua de lechuga hidropónica a los 28 días después de trasplante?***

Esta pregunta nos invita a calcular la Eficiencia del Uso del Agua gravimétrica (WUE gravimétrica), analizando en qué ambiente obtuvimos una mayor cantidad de gramos de lechuga por litro de agua. Antes de mostrar los resultados, es necesario aclarar que la WUE gravimétrica puede calcularse de muchas formas distintas. La fórmula general para el WUE es:

<p align="center">
  <img src="images/10-formula-wue-grav.png" width="350" alt="Fórmula WUE gravimétrica">
</p>

En la literatura se suelen omitir los detalles del cálculo, por lo que se dificulta la comparación de estos valores entre distintos estudios considerando que tanto el concepto de biomasa como el de consumo hídrico son bastante amplios y no permiten establecer un marco de referencia al momento de contrastar los resultados. Así, en este experimento, la WUE gravimétrica se calculó de 4 formas distintas:

<div align="center">

| Gráfico WUE gravimétrica | Biomasa utilizada (g) | Consumo hídrico total (L) | 
|---|---|---|
| a)  | Peso fresco de hojas | Consumo en un ciclo de cultivo | 
| b)  | Peso fresco total (peso fresco hojas + peso fresco raíces) | Consumo en un ciclo de cultivo | 
| c)  | Peso seco de hojas | Consumo en un ciclo de cultivo | 
| d)  | Peso seco total (peso seco hojas + peso seco raíces) | Consumo en un ciclo de cultivo | 

</div>

Para el consumo hídrico, solo se consideró el consumo de solución nutritiva durante un ciclo de cultivo correspondiente a 28 días, calculado como la suma de los litros de solución nutritiva consumidos a diario por la mesa completa. En ese periodo, la solución nutritiva de la piscina no fue rellenada ni renovada. No se consideró el agua de la limpieza inicial ni final, ni tampoco se diferenciaron los consumos por evaporación de los consumos de transpiración.

<h3 align="center">Cálculo WUE gravimétrica lechugas a los 28 días después de trasplante</h3>

<table>
    </td>
    <td width="35%">
      <img src="plot/10-grafico-wue-gravimetrica.png"
           alt="WUE gravimétrica"
           width="100%">
    </td>
  </tr>
</table>

<sub>**Nota**: De un total de 1.792 datos utilizados para el cálculo del volumen de agua, 6 datos anómalos fueron reemplazados con una interpolación mediante el promedio de su valores inmediatamente anterior y posterior.</sub>


En la figura, podemos observar que en todos los casos las plantas producidas bajo el ambiente del tratamiento 2 (T2) presentan una mayor WUE gravimétrica, es decir, se produjeron más gramos por litro de agua, obteniendo una mayor Eficiencia en el Uso del Agua. En invierno, el promedio de la WUE del tratamiento 2 fue entre un 37,4 y un 38,3% superior a la del tratamiento 1, mientras que en verano, esta diferencia fue de entre un 46,3 y un 47,1 %. 

### Respuesta a pregunta exploratoria:

El ambiente del tratamiento 2 es el que permite producir una mayor cantidad de gramos por litro de agua en lechuga hidropónica a los 28 días después de trasplante, especialmente en verano, calculado bajo cuatro metodologías de cálculo de WUE diferentes.

### :seedling: Comparación Eficiencia del Uso del Agua gravimétrica y fisiológica

***El ambiente donde se produce la mayor Eficiencia del Uso del Agua gravimétrica a los 28 días después de trasplante, ¿es el mismo donde se produce la mayor Eficiencia del Uso del Agua fisiológica?***

Como el ambiente donde se producía la mayor WUE gravimétrica era el tratamiento 2, para responder esta interrogante analizaremos si en el mismo tratamiento también observamos mayores valores de WUE fisiológica.

A partir de los datos colectados, podemos medir dos indicadores de WUE fisiológica: la WUE instantánea y la WUE intrínseca. 

En la planilla correspondiente a las lechugas, podemos observar los siguientes datos obtenidos a partir de un IRGA (InfraRed Gas Analyzer):

<div align="center">

| Variable | Símbolo | Unidad | 
|---|---|---|
| Tasa de asimilación neta de CO₂  | A | µmol CO₂ m⁻² s⁻¹ | 
| Tasa de transpiración  | E | mmol H₂O m⁻² s⁻¹ | 
| Conductancia estomática al vapor de agua  | gₛ | mol H₂O m⁻² s⁻¹ | 

</div>

Las fórmulas para cada indicador son las siguientes:


### WUE instantáneo:

<p align="center">
  <img src="images/11-formula-wue-insta.png" width="45%" alt="WUE instantáneo">
  </p>

### WUE intrínseco:

  <p align="center">
  <img src="images/12-formula-wue-intri.png" width="45%" alt="WUE intrínseco">
</p>

En la literatura, estos valores suelen medirse al punto de cosecha. Por lo tanto, compararemos ambos indicadores a los 28 días después de transplante (DAT).

Los resultados fueron los siguientes:

| Temporada | Tratamiento | A (µmol CO₂ m⁻² s⁻¹) | E (mmol H₂O m⁻² s⁻¹) | gs (mol H₂O m⁻² s⁻¹) | WUE inst. (µmol CO₂ mmol⁻¹ H₂O) | WUE intri. (µmol CO₂ mol⁻¹ H₂O) |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Invierno | 1 | 11.87 ± 2.08 | 2.91 ± 0.53 | 0.314 ± 0.060 | 4.08 ± 0.03 | 37.96 ± 0.65 |
| Invierno | 2 | 15.60 ± 1.99 | 3.80 ± 0.53 | 0.410 ± 0.060 | 4.11 ± 0.06 | 38.16 ± 0.84 |
| Verano | 1 | 15.51 ± 2.45 | 3.90 ± 0.64 | 0.407 ± 0.069 | 3.98 ± 0.02 | 38.09 ± 0.33 |
| Verano | 2 | 21.60 ± 1.82 | 5.40 ± 0.43 | 0.567 ± 0.039 | 4.01 ± 0.02 | 38.18 ± 0.52 |

Para ambas temporadas, el tratamiento 2 muestra mayores tasas de asimilación de CO₂, transpiración y conductancia estomática. En valores porcentuales, el T2 superó al T1 en asimilación de CO₂ entre un 31,4 y 39,3%, en transpiración entre un 30,5 y 38,6% y en conductancia estomática entre un 30,7 y un 39,1%. Sin embargo, estos incrementos no se reflejan en una mayor WUE fisiológica ni cuando es medida como WUE instantáneo ni como WUE intrínseco.

### Respuesta a pregunta exploratoria:

El ambiente donde se produce la mayor WUE gravimétrica no es donde se genera la mayor WUE fisiológica a cosecha debido a que no existen grandes diferencias en estos parámetros entre ambos tratamientos.

## 	:pushpin: Conclusiones

- El tratamiento 2 presentó condiciones ambientales potencialmente más favorables para aumentar la Eficiencia en el Uso del Agua (WUE), especialmente durante el verano, al combinar un menor Déficit de Presión de Vapor (DPV) con una mayor Integral Diaria de Luz (DLI).
- El tratamiento 2 presentó una mayor WUE gravimétrica en ambas temporadas, logrando una mayor producción de biomasa por unidad de agua consumida durante el ciclo de cultivo.
- A escala fisiológica, el tratamiento 2 presentó mayores tasas de asimilación de CO₂, transpiración y conductancia estomática. Sin embargo, las diferencias en ambos indicadores de WUE fisiológica fueron mínimas entre tratamientos.
- Una mayor WUE gravimétrica no necesariamente se refleja en una mayor WUE fisiológica instantánea, lo que evidencia la importancia de evaluar la Eficiencia en el Uso del Agua a distintas escalas espaciales y temporales.

## :books: Bibliografía
- Albornoz, F.; del Río, C.; Carter, V.; Escobar, R.; Vásquez, L. (2023). Fog Water Collection for Local Greenhouse Vegetable Production in the Atacama Desert. Sustainability, 15, 15720. https://doi.org/10.3390/su152215720
- Albornoz, F., Vilches, I., del Río, C., & Carter, V. (2024). Soilless Production of Lettuce (Lactuca sativa) in the Atacama Desert Using Fog Water: Water Quality and Produce Mineral Composition. Horticulturae, 10(9). https://doi.org/10.3390/horticulturae10090957
- Beck, H. E., Zimmermann, N. E., McVicar, T. R., Vergopolan, N., Berg, A., & Wood, E. F. (2018). Present and future köppen-geiger climate classification maps at 1-km resolution. Scientific Data, 5. https://doi.org/10.1038/sdata.2018.214
- Yáñez, R., Navea, J., & Jara, B. (2023). Inseguridad alimentaria en Chile: una perspectiva multidimensional. https://rimisp.org/inseguridad-alimentaria-en-chile-una-perspectiva-multidimensional/

# 2. Documentación técnica del repositorio

## :file_folder: Estructura del repositorio

```text
wue-lettuce-atacama-desert/
│
├── data/                               # Bases de datos utilizadas
│   ├── data-literature-fog.xlsx          # Datos bibliográficos de captación de niebla
│   ├── data-raw-hobo-inside.xlsx         # Datos ambientales interior del invernadero
│   ├── data-raw-hobo-outside.xlsx        # Datos ambientales exterior del invernadero
│   ├── data-raw-lettuce.xlsx             # Datos de biomasa y fisiología de lechugas
│   └── data-raw-pool.xlsx                # Datos de las piscinas de cultivo
│
├── images/                             # Imágenes de apoyo y contextualización
│
├── scripts/                            # Scripts de validación y análisis en R
│   ├── 01-mapa-lugares-estudio.R         # Creación mapa estudio niebla
│   ├── 02-grafico-niebla-comparativo.R   # Gráfico de barras captación de niebla
│   ├── 03-validacion-ambiental.R         # Validación datos data-raw-hobo-inside y data-raw-hobo-outside
│   ├── 04-heatmap-dpv-comparativo.R      # Mapa de calor DPV interior y exterior invernadero
│   ├── 05-regresion-dpv.R                # Regresión lineal DVP interior v/s DPV exterior invernadero
│   ├── 06-boxplot-dli-inside.R           # Diagrama de caja DLI interior invernadero
│   ├── 07-validacion-lechugas.R          # Validación datos data-raw-lettuce
│   ├── 08-validacion-piscinas.R          # Validación datos data-raw-pool
│   ├── 09-validacion-biomasa-agua.R      # Validación datos WUE gravimétrica con script 07 y 08
│   ├── 10-grafico-wue-gravimetrica.R     # Gráfico de barras WUE gravimétrica
│   └── 11-tabla-wue-fisiologica.R        # Tabla resultados WUE fisiológica
│
├── plot/                               # Figuras y tablas en formato PNG y Markdown
│   ├── 01-mapa-lugares-estudio.png
│   ├── 02-grafico-niebla-comparativo.png
│   ├── 03-sin-figura.txt                 # Archivo tipo texto para mantener numeración correlativa al script asociado
│   ├── 04-heatmap-dpv-comparativo.png
│   ├── 05-regresion-dpv.png
│   ├── 06-boxplot-dli-inside.png
│   ├── 07-sin-figura.txt                 # Archivo tipo texto para mantener numeración correlativa al script asociado
│   ├── 08-sin-figura.txt                 # Archivo tipo texto para mantener numeración correlativa al script asociado
│   ├── 09-sin-figura.txt                 # Archivo tipo texto para mantener numeración correlativa al script asociado
│   ├── 10-grafico-wue-gravimetrica.png
│   ├── 11-tabla-wue-fisiologica.md
│   └── 11-tabla-wue-fisiologica.png
│
├── pdf/                                # Figuras y tablas en formato PDF (misma estructura que plot/)
│
├── renv/                               # Configuración del entorno de R
│   ├── .gitignore
│   ├── activate.R
│   └── settings.json
│
├── .gitignore                          
├── .Rprofile                           # Activación automática de renv
├── renv.lock                           # Registro de dependencias y sus versiones
├── prompt-datos-simulados.md           # Archivo .md del prompt para simulación de datos
├── README.md                           # Documentación general del proyecto
└── wue-lettuce-atacama-desert.Rproj    # Archivo del proyecto de RStudio
```

## 	:memo: Diccionarios

Para la base de datos de lechugas, uso de agua y ambiente de invernadero se consideraron las siguientes variables:

### :leafy_green: data-raw-lettuce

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
| a_leaves_umol-m2-s1 | Fotosíntesis neta, en µmol CO₂ m⁻² s⁻¹ | Numérica | >0 (sin NA)|
| e_leaves_umol-m2-s1 | Transpiración, en mmol H₂O m⁻² s⁻¹ | Numérica | >0 (sin NA)|
| gs_leaves_umol-m2-s1 | Conductancia estomática, en mmol H₂O m⁻² s⁻¹ | Numérica | >0 (sin NA)|

### :droplet: data-raw-pool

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

### :house_with_garden: data-raw-hobo-inside y data-raw-hobo-outside

| Variable | Significado | Tipo | Valores admitidos|
|---|---|---|---|
| id | ID de cada entrada | Entero | 1 - 43776, sin duplicados (sin NA) |
| date_hobo-in_iso / date_hobo-out_iso| Fecha de cada dato | Fecha formato ISO | Desde mayo 2026 a febrero 2027 (sin NA) |
| time_hobo-in_hhmmss / time_hobo-out_hhmmss| Hora de cada dato | Hora en formato HHmmss | 00:00:00 a 23:50:00, cada 10 minutos (sin NA) |
| radiation_hobo-in_umol-m2-s1 / radiation_hobo-out_umol-m2-s1 | Dato de sensor de radiación PAR, en µmol m⁻² s⁻¹| Numérica | 0 - 2200 (sin NA) |
| temperature_hobo-in_c / temperature_hobo-out_c | Dato de sensor de temperatura, en °C| Numérica | 0 - 50 (sin NA) |
| hr_hobo-in_% / hr_hobo-out_% | Dato de sensor de humedad relativa, en % | Numérica | 1 - 100 (sin NA) |

## 	:clipboard: Validación de datos

Este estudio realizó una validación de los datos de las planillas utilizadas. Se realizaron 3 scripts de validación general basada en las variables y sus valores admitidos señalados en la sección "Diccionarios" y uno exclusivamente para el cálculo de la WUE gravimétrica. Posterior a la validación general, se incluyó una revisión de los datos basada en su secuencia, cantidad, duplicidad, presencial de NA, etc. para la búsqueda de valores anómalos, tal como se indica en el siguiente cuadro:

| Script | Variables validadas | Validación diccionario | Valores anómalos encontrados y corregidos |
|---|---|---|---|
|`03-validacion-ambiental.R`| Temperatura, humedad relativa y radiación | OK |---|
|`07-validacion-lechugas.R`| Peso fresco y seco de parte aérea y raíces | OK | Se identifican 14 registros con valores anómalos de biomasa y se excluyen para su uso posterior |
|`08-validacion-piscinas.R`| Número de plantas, volumen de la piscina| OK | Se identifican 6 valores anómalos de volumen de la piscina y se interpolan para su uso posterior |
|`09-validacion-biomasa-agua.R`| variables usadas en script `07-validacion-lechugas.R` y script `08-validacion-piscinas.R` | OK |---|

Los datos anómalos de biomasa de lechuga se excluyeron para uso posterior debido a que no generan un impedimento para calcular las variables deseadas en el estudio. En cambio, los valores anómalos de volumen de las piscinas fueron interpolados mediante un promedio debido a la necesidad de utilizar estos datos para los cálculos de las variables deseadas.

Al momento de utilizar los datos para realizar figuras y gráficos, se realizó una validación extra de los datos basada en valores esperados y se encontró solo una anomalía en los valores de radiación PAR de la planilla  [data-raw-hobo-inside](data/data-raw-hobo-inside.xlsx). Los valores nocturnos de radiación PAR, entre las 0-4 am, muestran un registro residual de 1,2 µmol m⁻² s⁻¹, por lo que se reemplazan todos los registros menores a 1,2 por 0. El detalle del procedimiento se encuentra registrado en el script `06-boxplot-dli-inside.R`. 


## 	:clipboard: Otros 

- Para mantener la misma numeración entre los scripts y las figuras generadas a partir de ellos, se crearon 4 archivos "sin figura" en formato .txt en la carpeta [`plot/`](plot/) y su réplica en la carpeta [`pdf/`](pdf/).

La numeración de estos archivos sin figura corresponden a la numeración de los scripts creados para la validación de los datos.


## :package: Reproducibilidad del repositorio

Este proyecto fue desarrollado utilizando R (versión 4.6.1) y RStudio.

Para facilitar la reproducibilidad de los análisis, se utilizó el paquete `renv`, que permite gestionar las dependencias del proyecto y registrar las versiones de los paquetes utilizados en el archivo `renv.lock`.

Para reproducir los análisis:

1. Clonar o descargar el repositorio.
2. Abrir el proyecto en RStudio haciendo doble clic sobre el archivo [wue-lettuce-atacama-desert.Rproj](wue-lettuce-atacama-desert.Rproj) del repositorio descargado.
3. Ejecutar en la consola de R:

   ```r
   renv::restore()
   ```
Este comando instalará las dependencias del proyecto de acuerdo con las versiones registradas en el archivo `renv.lock`. Este proceso puede tardar algunos minutos y requiere conexión a internet si los paquetes no están disponibles localmente. Si se solicita confirmación para instalar los paquetes, ingresar `y`.

Si el entorno se encuentra correctamente sincronizado, se obtendrá el siguiente mensaje:

> No issues found -- the project is in a consistent state.

4. Comprobar la consistencia del entorno:

   ```r
   renv::status()
   ```

5. Ejecutar los scripts de la carpeta `scripts/` siguiendo su orden numérico. Esto puede realizarse abriendo cada script y seleccionando la opción **Source** en RStudio, o directamente desde la consola de R. Por ejemplo:

   ```r
   source("scripts/01-mapa-lugares-estudio.R")

La biblioteca local de paquetes no se incluye en el repositorio, ya que puede reconstruirse a partir del archivo `renv.lock`.

## :pink_heart: Agradecimientos e inspiraciones :star2:

- Agradezco en primer lugar a la profesora [Sara Acevedo](https://github.com/Saryace), por mostrarnos y enseñarnos con mucha paciencia esta herramienta tan valiosa que ha inspirado una nueva forma de ver mis próximos pasos en el estudio de mi doctorado.
- A [Francisca Narbona](https://github.com/francisca-imn), en cuyo repo [mbl-fog-dew-thermodynamics](https://github.com/francisca-imn/mbl-fog-dew-thermodynamics) me inspiré para ordenar y estructurar este repositorio.
- A [Danurys Lara](https://github.com/danurys), que luego de la clase de revisiones del viernes 27 de noviembre mostró muy buenas ideas para incorporar en mi propio repo.
- Especialmente a [Mariana Moreno](https://github.com/runaweay). Gracias por su apoyo durante todo el semestre y por explicarme cosas básicas que no entendía al estar introduciéndome en R. Gracias amiga!! :heart_hands:






