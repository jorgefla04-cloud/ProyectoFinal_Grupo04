# Sistema Integrado de Generación, Adquisición y Procesado Digital de Señales en SoC Zynq-7000

Proyecto Final de la asignatura **Diseño de Circuitos y Sistemas Electrónicos**  
Grado en Ingeniería Electrónica Industrial y Automática — Universidad Rey Juan Carlos (Curso 2026-27)

* **Autores:** Jorge Flores Álvarez y Javier Gómez
* **Grupo:** 04_MUX
* **Plataforma hardware:** Digilent Zybo Z7-10 (`xc7z010clg400-1`) + Pmod DA2 + Pmod AD1

---

## Descripción general de la arquitectura

El sistema integra en un único diseño heterogéneo **ARM Cortex-A9 (PS) + FPGA (PL a 200 MHz)** tres periféricos personalizados interconectados mediante bus **AMBA AXI4-Lite**:

1. **Subsistema DAC (`DACSINAXI20`):** Síntesis cíclica autónoma de formas de onda de 12 bits desde memoria Block RAM interna ($16.384 \times 12\text{ bits}$) mediante protocolo SPI a **25 MHz** hacia el **Pmod DA2** (DAC121S101).
2. **Subsistema ADC (`ADCSINAXI`):** Adquisición SPI a **20 MHz** desde el **Pmod AD1** (AD7476A) con tasa efectiva de **1,105 MSPS** ($905\text{ ns}$/muestra), configurable en modo ráfaga única de $16.384$ muestras o flujo continuo (`cont_mode`).
3. **Subsistema DSP (`DSP_Top`):** Coprocesador hardware conectado en paralelo a la salida en vivo del ADC que calcula simultáneamente el **Valor Absoluto Medio (MAV)** sobre ventanas de $2^{14}$ muestras (mediante desplazamiento lógico `>> 14`) y la **frecuencia** mediante detección de cruce por cero con histéresis *Schmitt Trigger* y *timeout* de $0,5\text{ s}$.
4. **Control interactivo UART:** Aplicación embebida *bare-metal* en Vitis (`main.c`) que permite conmutar en tiempo real el tipo de onda (senoidal, cuadrada, triangular y diente de sierra), la amplitud (16 niveles) y la frecuencia, además de visualizar la telemetría de amplitud y frecuencia medida por hardware.

---

## Estructura del repositorio

* `ModulosDAC/` — Entidades VHDL sintetizables del subsistema DAC (`DACSINAXI20`, `RAM`, `AddrCtrl`, `DACController` y periférico AXI4-Lite).
* `ModulosDAC_tb/` — Bancos de pruebas (*testbenches*) en VHDL para la verificación individual y estructural del DAC.
* `ModulosADC/` — Entidades VHDL sintetizables del subsistema ADC (`ADCSINAXI`, `ADCController`, `AddrCtrl_ADC`, `RAM_ADC` y periférico AXI4-Lite).
* `ModulosADC_tb/` — Bancos de pruebas (*testbenches*) en VHDL para la verificación del protocolo SPI y captura de ventanas del ADC.
* `ModulosTecProcesamiento/` — Entidades VHDL sintetizables del coprocesador DSP (`DSP_Top`, `MAV_Calc`, `FreqMeter` y periférico AXI4-Lite).
* `ModulosTecProcesamiento_tb/` — Bancos de pruebas (*testbenches*) en VHDL para la validación de histéresis, periodo y cálculo MAV.
* `Software/` — Código fuente en lenguaje C (`main.c`) ejecutado en el procesador ARM Cortex-A9 en Vitis.
* `Constraints/` — Archivo de restricciones físicas (`Zybo-Z7-10-Master.xdc`) con la asignación de pines Pmod.
* `Hardware/` — Archivo de definición hardware (`design_1_wrapper.xsa`) y *bitstream* (`design_1_wrapper.bit`) generados en Vivado.
