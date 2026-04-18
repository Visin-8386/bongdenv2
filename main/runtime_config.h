#pragma once

/*
 * Runtime-editable project settings.
 *
 * Edit values in this file before build/flash when you need to change
 * environment-dependent parameters (server IP, Wi-Fi defaults, provisioning mode).
 */

/* GPIO mapping */
#define CFG_RELAY_GPIO GPIO_NUM_4
#define CFG_RELAY_ACTIVE_LOW 1
#define CFG_SWITCH_GPIO GPIO_NUM_3

/* Boot behavior
 * 0: connect using Wi-Fi defaults below
 * 1: force BLE provisioning every boot (erase stored Wi-Fi)
 */
#define CFG_USE_QR_PROVISIONING 1

/* Used only when CFG_USE_QR_PROVISIONING = 0 */
#define CFG_DEFAULT_WIFI_SSID "Bamos Coffee"
#define CFG_DEFAULT_WIFI_PASS "bamosxinchao"

/* BLE provisioning */
#define CFG_PROV_SERVICE_NAME "PROV_Sin"
#define CFG_PROV_POP "12345678"
#define CFG_PROV_TRANSPORT "ble"

/* Global server config
 * Auto-read from .env by CMake at build time.
 * The values below are only used as fallback if .env is missing.
 */
#ifdef CFG_SERVER_IP_FROM_ENV
  #define CFG_SERVER_IP CFG_SERVER_IP_FROM_ENV
#else
  #define CFG_SERVER_IP "192.168.137.1"
#endif

#ifdef CFG_BACKEND_PORT_FROM_ENV
  #define CFG_BACKEND_PORT CFG_BACKEND_PORT_FROM_ENV
#else
  #define CFG_BACKEND_PORT "3000"
#endif

/* Backend endpoint */
#define CFG_BACKEND_BASE_URL "http://" CFG_SERVER_IP ":" CFG_BACKEND_PORT
#define CFG_BACKEND_HEARTBEAT_PATH "/api/devices/heartbeat"
#define CFG_BACKEND_HEARTBEAT_URL CFG_BACKEND_BASE_URL CFG_BACKEND_HEARTBEAT_PATH
