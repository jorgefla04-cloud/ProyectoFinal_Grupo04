#include <stdio.h> // Libreria estandar de C
#include <math.h> // Libreria matematica para sin y fmod
#include "xparameters.h" // Definiciones de direcciones base de los perifericos .xsa
#include "xil_io.h" // Funciones de lectura/escritura de registros AXI
#include "xil_printf.h" // Printf para sistemas embebidos
#include "xuartps_hw.h" // Para consultar la UART
#include "sleep.h" // Funciones de retardo

// Direcciones base asignadas en vivado para los 3 perifericos
#define ADC_BASEADDR XPAR_AXI4LITE_ADC_0_S00_AXI_BASEADDR    // 0x43C00000 Pmod AD1
#define DAC_BASEADDR XPAR_DACCONAXI_0_S00_AXI_BASEADDR       // 0x43C10000 Pmod DA2
#define DSP_BASEADDR XPAR_AXI4LITE_DSP_0_S00_AXI_BASEADDR    // 0x43C20000 MAV y FREQ

#define NUM_MUESTRAS 16384 // Tamaño completo de la RAM del DAC (14 bits)
#define OFFSET_DAC 2048.0 // Offset en mitad de 2^12 (1,65 V)
#define PASO_AMP 128// 16 niveles * 128 = 2048 cuentas. IMPORTANTE VER EN CLASE EK 14 (IDEAL 128)
#define PI 3.14159265358979323846 // Numero pi
#define FCLK 200000000.0 // Reloj (200 MHz)

extern char inbyte(void); // Funcion de lectura de un byte desde la UART0

typedef enum { // 4 formas de onda seleccionables por el usuario
	ONDA_SENOIDAL = 1,
    ONDA_CUADRADA = 2,
    ONDA_TRIANGULAR = 3,
    ONDA_SIERRA = 4
} TipoOnda;

static const int ciclos_tabla[5] = {32, 64, 128, 256, 512}; // Numero de ciclos almacenados en las 16384 muestras

static const char* freq_texto[5] = { // Etiquetas de frecuencia correspondientes a cada entrada de ciclo
		"~1.35 kHz (32 ciclos)", // Índice 0: 32 * 42,27 Hz = 1.352 Hz
		"~2.71 kHz (64 ciclos)", // Índice 1: 64 * 42,27 Hz = 2.705 Hz
		"~5.41 kHz (128 ciclos)", // Índice 2: 128 * 42,27 Hz = 5.410 Hz
		"~10.82 kHz (256 ciclos)", // Índice 3: 256 * 42,27 Hz = 10.821 Hz
		"~21.64 kHz (512 ciclos)" // Índice 4: 512 * 42,27 Hz = 21.642 Hz
		"~43.28 kHz (1024 ciclos)"
};

const char* nombre_onda(TipoOnda onda) { // Funcion que devuelve el nombre de la forma de onda actual
    switch (onda) {
        case ONDA_SENOIDAL: return "Senoidal";
        case ONDA_CUADRADA: return "Cuadrada";
        case ONDA_TRIANGULAR: return "Triangular";
        case ONDA_SIERRA: return "Diente de sierra";
        default: return "Desconocida";
    }
}

void cargar_onda_dac(TipoOnda onda, int nivel_amp, int idx_freq) { // Sintetiza las 16384 muestras de la forma de onda elegida y las vuelca en la RAM del DAC
    int ciclos = ciclos_tabla[idx_freq]; // Obtiene el numero de ciclos para la frecuencia obtenida
    double amplitud = (double)nivel_amp * PASO_AMP; // Calcula la amplitud pico en cuentas

    for (int i = 0; i < NUM_MUESTRAS; i++) { // Recorre las 16384 direcciones de la RAM
        double fase = fmod((double)ciclos * (double)i / (double)NUM_MUESTRAS, 1.0); // Calcula la fase dentro del ciclo actual en el intervalo [0.0 - 1.0)
        double valor_norm = 0.0; // Valor instantaneo normal en el rango [-1.0 - +1.0]

        switch (onda) { // Dependiendo del tipo de onda actual, calcula el valor normal de esta
            case ONDA_SENOIDAL:
                valor_norm = sin(2.0 * PI * fase);
                break;

            case ONDA_CUADRADA:
                valor_norm = (fase < 0.5) ? 1.0 : -1.0;
                break;

            case ONDA_TRIANGULAR:
                if (fase < 0.25) {
                    valor_norm = 4.0 * fase;
                } else if (fase < 0.75) {
                    valor_norm = 2.0 - 4.0 * fase;
                } else {
                    valor_norm = 4.0 * fase - 4.0;
                }
                break;

            case ONDA_SIERRA:
                valor_norm = 2.0 * fase - 1.0;
                break;
        }

        int muestra_int = (int)(OFFSET_DAC + amplitud * valor_norm); // Desplaza la onda al offset de 1,65 V y escala por la amplitud seleccionada
        if (muestra_int < 0)    muestra_int = 0; // Limite inferior maximo 0
        if (muestra_int > 4095) muestra_int = 4095; // Limite superior maximo 4096

        // Secuencia de escritura sincrona en la RAM
        Xil_Out32(DAC_BASEADDR + 0x08, (u32)i); // Reg2: fija la direccion de escritura addr_wr
        Xil_Out32(DAC_BASEADDR + 0x04, (u32)muestra_int); // Reg1: Coloca el dato de 12 bits data_in
        Xil_Out32(DAC_BASEADDR + 0x00, 0x00000001); // Reg0: activa wr_en = '1' para grabar en RAM
        Xil_Out32(DAC_BASEADDR + 0x00, 0x00000000); // Reg0: desactiva wr_en = '0' tras completar la escritura
    }
}

// Imprime por la UART la configuracio n actual del generador y los controles de teclado
void imprimir_menu(TipoOnda onda, int nivel_amp, int idx_freq) {
    int amp_cuentas = nivel_amp * (int)PASO_AMP; // Amplitud pico actual expresado en cuentas del DAC
    int amp_mv = (amp_cuentas * 3300) / 4095; // Conversion de la amplitud pico a mV

    xil_printf(" GENERADOR DE FUNCIONES Y ANALIZADOR EN TIEMPO REAL \r\n");
    xil_printf(" Config actual -> Onda: %s | Amp: Nivel %2d/16 (%4d cuentas / %4d mVp) | Freq: %s\r\n",
               nombre_onda(onda), nivel_amp, amp_cuentas, amp_mv, freq_texto[idx_freq]);
    xil_printf("--------------------------------------------------------------\r\n");
    xil_printf(" Controles teclado (en Vitis Serial Terminal):\r\n");
    xil_printf("   [1] Senoidal   [2] Cuadrada   [3] Triangular   [4] Diente de sierra\r\n");
    xil_printf("   [+] Subir amplitud (1..16)   [-] Bajar amplitud (1..16)\r\n");
    xil_printf("   [f] Subir frecuencia (1..5)  [d] Bajar frecuencia (1..5)\r\n");
    xil_printf("   [m] Mostrar este menu de nuevo\r\n");
    xil_printf("--------------------------------------------------------------\r\n");
}

int main() {
    TipoOnda onda_actual = ONDA_SENOIDAL; // Forma de onda inicial
    int nivel_amp = 16;   // Nivel de amplitud inicial
    int idx_freq  = 3;    // Frecuencia inicial

    // Carga la forma de onda inicial en las 16384 posiciones de RAM del DAC
    cargar_onda_dac(onda_actual, nivel_amp, idx_freq);

    // Arranca DAC en emision continua
    Xil_Out32(DAC_BASEADDR + 0x0C, 0x00000001);
    Xil_Out32(DAC_BASEADDR + 0x0C, 0x00000000);

    // Arranca ADC en MODO CONTINUO (cont_mode = 1, axi_start = 1 -> 0)
    Xil_Out32(ADC_BASEADDR + 0x00, 0x00000003);
    Xil_Out32(ADC_BASEADDR + 0x00, 0x00000002);

    imprimir_menu(onda_actual, nivel_amp, idx_freq); // imprime instrucciones de los printfs
    usleep(50000); // Espera de 50 ms

    int contador_print = 0;

    while (1) {
        // Comprobar si el usuario ha pulsado una tecla en el terminal serie (sin bloquear)
        if (XUartPs_IsReceiveData(STDIN_BASEADDRESS)) {
            char tecla = inbyte();
            int actualizar = 0;

            switch (tecla) { // Case de eleccion de onda y de subir o bajar la frecuencia y amplitud y despliegue de menu
                case '1':
                    onda_actual = ONDA_SENOIDAL;
                    actualizar = 1;
                    break;
                case '2':
                    onda_actual = ONDA_CUADRADA;
                    actualizar = 1;
                    break;
                case '3':
                    onda_actual = ONDA_TRIANGULAR;
                    actualizar = 1;
                    break;
                case '4':
                    onda_actual = ONDA_SIERRA;
                    actualizar = 1;
                    break;
                case '+':
                case 'a':
                case 'A':
                    if (nivel_amp < 16) {
                        nivel_amp++;
                        actualizar = 1;
                    }
                    break;
                case '-':
                case 's':
                case 'S':
                    if (nivel_amp > 1) {
                        nivel_amp--;
                        actualizar = 1;
                    }
                    break;
                case 'f':
                case 'F':
                    if (idx_freq < 5) {
                        idx_freq++;
                        actualizar = 1;
                    }
                    break;
                case 'd':
                case 'D':
                    if (idx_freq > 0) {
                        idx_freq--;
                        actualizar = 1;
                    }
                    break;
                case 'm':
                case 'M':
                    imprimir_menu(onda_actual, nivel_amp, idx_freq);
                    break;
                default:
                    break;
            }

            if (actualizar) {
                cargar_onda_dac(onda_actual, nivel_amp, idx_freq);
                imprimir_menu(onda_actual, nivel_amp, idx_freq);
                usleep(30000); // Deja estabilizar una ventana completa del DSP
                contador_print = 10; // Fuerza impresion inmediata de las nuevas medidas
            }
        }

        // Imprime telemetria MAV y Frecuencia cada ~1 segundo (10 * 100 ms)
        if (contador_print >= 10) {
            contador_print = 0;

            u32 status       = Xil_In32(DSP_BASEADDR + 0x0C);
            u32 mav_cuentas  = Xil_In32(DSP_BASEADDR + 0x04) & 0x0FFF;
            u32 period_ticks = Xil_In32(DSP_BASEADDR + 0x08);

            int mav_mv  = ((int)mav_cuentas * 3300) / 4095;
            int freq_hz = 0;
            if ((status & 0x02) && period_ticks > 0) {
                freq_hz = (int)(FCLK / (double)period_ticks);
            }

            xil_printf("[%s | Amp %2d/16] Status: 0x%02X | MAV: %4d cuentas (%4d mV) | Freq: %6d Hz\r\n",
                       nombre_onda(onda_actual), nivel_amp, status, mav_cuentas, mav_mv, freq_hz);
        }

        usleep(100000); // 100 ms
        contador_print++;
    }

    return 0;
}
