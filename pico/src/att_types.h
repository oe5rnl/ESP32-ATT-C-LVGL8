#pragma once

/* Attenuator Type Constants
 * Determined by voltage on ADC0 (GPIO26 / A0)
 *
 *  U_ADC            Type
 *  0.0 V .. 0.7 V   ATTENUATOR_RS_141DB   J5: Jumper 1-3
 *  0.9 V .. 1.5 V   ATTENUATOR_26_5GHz    J5: offen, R10=15k, R11=10k (1.32 V)
 *  1.7 V .. 2.3 V   ATTENUATOR_B          J5: offen, R10=10k, R11=15k (1.98 V)
 *  2.4 V .. 3.3 V   ATTENUATOR_RS_135DB   J5: Jumper 2-4
 *
 *  Pin-Nummern wie auf der Platine V1.1, siehe docs/jumper_j5.svg
 */

#define ADC_SELECT_PIN   A0  // GPIO26

#define ATTENUATOR_RS_135DB  0   // R&S 135 dB, bistabile Relais, 5 dB Schritte
#define ATTENUATOR_RS_141DB  1   // RS-141 dB, bistabile Relais
#define ATTENUATOR_B         2   // Unbekannt / nicht implementiert
#define ATTENUATOR_26_5GHz   3   // R&S 26.5 GHz, 110 dB, 10 dB Schritte

/* Returns the current attenuator type based on ADC0 voltage.
 * Declared here, defined in main.cpp. */
int getAttenuator();
