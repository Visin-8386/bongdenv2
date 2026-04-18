#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

#include "driver/gpio.h"
#include "esp_bt.h"
#include "esp_event.h"
#include "esp_http_server.h"
#include "esp_http_client.h"
#include "esp_log.h"
#include "esp_mac.h"
#include "esp_netif.h"
#include "esp_system.h"
#include "esp_wifi.h"
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"
#include "nvs_flash.h"
#include "qrcode.h"
#include "runtime_config.h"
#include "wifi_provisioning/manager.h"
#include "wifi_provisioning/scheme_ble.h"

#define RELAY_GPIO CFG_RELAY_GPIO
#define RELAY_ACTIVE_LOW CFG_RELAY_ACTIVE_LOW

#define SWITCH_GPIO CFG_SWITCH_GPIO

#define WIFI_CONNECTED_BIT BIT0
#define WIFI_FAIL_BIT BIT1
#define WIFI_PROV_DONE_BIT BIT2
#define WIFI_MAXIMUM_RETRY 10
#define WIFI_CONNECT_TIMEOUT_MS 15000
#define WIFI_BOOT_CONNECT_ATTEMPTS_BEFORE_PROV 3
#define HEARTBEAT_MAX_RETRY 3
#define HEARTBEAT_RETRY_DELAY_MS 1500

#define USE_QR_PROVISIONING CFG_USE_QR_PROVISIONING

/* Chi dung khi USE_QR_PROVISIONING = 0 */
#define DEFAULT_WIFI_SSID CFG_DEFAULT_WIFI_SSID
#define DEFAULT_WIFI_PASS CFG_DEFAULT_WIFI_PASS

#define PROV_SERVICE_NAME CFG_PROV_SERVICE_NAME
#define PROV_POP CFG_PROV_POP
#define PROV_TRANSPORT CFG_PROV_TRANSPORT
#define BACKEND_HEARTBEAT_URL CFG_BACKEND_HEARTBEAT_URL

static const char *TAG = "light_control";
static EventGroupHandle_t s_wifi_event_group;
static int s_retry_num = 0;
static bool s_light_on = false;
static volatile bool s_reprovision_task_running = false;

static const char *prov_fail_reason_to_str(wifi_prov_sta_fail_reason_t reason)
{
	switch (reason) {
	case WIFI_PROV_STA_AUTH_ERROR:
		return "Wi-Fi auth error (wrong SSID/password or AP rejects auth)";
	case WIFI_PROV_STA_AP_NOT_FOUND:
		return "Wi-Fi AP not found (SSID invisible/out of range)";
	default:
		return "Unknown provisioning station failure";
	}
}

static void log_provisioning_inputs(const char *service_name, const char *pop)
{
	size_t pop_len = pop ? strlen(pop) : 0;
	ESP_LOGI(TAG,
			 "Provisioning config: service_name=%s, transport=%s, pop_len=%u",
			 service_name ? service_name : "<null>",
			 PROV_TRANSPORT,
			 (unsigned)pop_len);

	if (pop_len < 8) {
		ESP_LOGW(TAG, "PoP length is %u (< 8). Security1 PoP should be strong and match phone input exactly.", (unsigned)pop_len);
	}
}

static void wifi_reset_status_bits(void)
{
	if (s_wifi_event_group != NULL) {
		xEventGroupClearBits(s_wifi_event_group, WIFI_CONNECTED_BIT | WIFI_FAIL_BIT | WIFI_PROV_DONE_BIT);
	}
	s_retry_num = 0;
}

static void relay_set(bool on);
static bool get_device_uid(char *buffer, size_t buffer_size);
static void report_ip_to_backend(const esp_ip4_addr_t *ip_addr);
static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data);
static void wifi_init_base(void);
static bool wifi_init_sta(bool use_default_credentials);
static void wifi_provisioning_start(bool force_start);
static void wifi_reset_status_bits(void);
static esp_err_t reprovision_handler(httpd_req_t *req);
static void reprovision_task(void *arg);
static bool wifi_connect_with_ble_fallback(bool use_default_credentials);

static void print_provisioning_qr(const char *service_name, const char *pop)
{
	char payload[160];
	int written = snprintf(payload,
						   sizeof(payload),
						   "{\"ver\":\"v1\",\"name\":\"%s\",\"pop\":\"%s\",\"transport\":\"%s\"}",
						   service_name,
						   pop,
						   PROV_TRANSPORT);

	if (written < 0 || written >= (int)sizeof(payload)) {
		ESP_LOGE(TAG, "Provisioning QR payload is too long");
		return;
	}

	ESP_LOGI(TAG, "Scan this QR with ESP BLE Prov: %s", payload);

	esp_qrcode_config_t cfg = {
		.display_func = esp_qrcode_print_console,
		.max_qrcode_version = 10,
		.qrcode_ecc_level = ESP_QRCODE_ECC_LOW,
		.user_data = NULL,
	};

	ESP_ERROR_CHECK(esp_qrcode_generate(&cfg, payload));
}

static void provisioning_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data)
{
	(void)arg;
	(void)event_data;

	if (event_base != WIFI_PROV_EVENT) {
		return;
	}

	switch (event_id) {
	case WIFI_PROV_START:
		ESP_LOGI(TAG, "Provisioning started");
		break;
	case WIFI_PROV_CRED_RECV:
		{
			wifi_sta_config_t *wifi_sta_cfg = (wifi_sta_config_t *)event_data;
			size_t pass_len = strnlen((const char *)wifi_sta_cfg->password, sizeof(wifi_sta_cfg->password));
			ESP_LOGI(TAG,
					 "Provisioning credentials received: ssid='%s', password_len=%u",
					 (const char *)wifi_sta_cfg->ssid,
					 (unsigned)pass_len);

			if (pass_len > 0 && pass_len < 8) {
				ESP_LOGW(TAG, "Wi-Fi password length is %u (< 8). WPA/WPA2 usually requires >= 8 chars.", (unsigned)pass_len);
			}
		}
		break;
	case WIFI_PROV_CRED_FAIL:
		{
			wifi_prov_sta_fail_reason_t *reason = (wifi_prov_sta_fail_reason_t *)event_data;
			ESP_LOGE(TAG,
					 "Provisioning failed: %s (code=%d)",
					 prov_fail_reason_to_str(*reason),
					 (int)(*reason));
			ESP_LOGW(TAG, "Check PoP in app, SSID/password, and keep phone close to ESP32 for BLE stability.");
		}
		xEventGroupSetBits(s_wifi_event_group, WIFI_FAIL_BIT);
		break;
	case WIFI_PROV_CRED_SUCCESS:
		ESP_LOGI(TAG, "Provisioning successful");
		break;
	case WIFI_PROV_END:
		wifi_prov_mgr_deinit();
		xEventGroupSetBits(s_wifi_event_group, WIFI_PROV_DONE_BIT);
		break;
	default:
		break;
	}
}

static void wifi_init_base(void)
{
	ESP_ERROR_CHECK(esp_netif_init());
	ESP_ERROR_CHECK(esp_event_loop_create_default());
	esp_netif_create_default_wifi_sta();

	wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
	ESP_ERROR_CHECK(esp_wifi_init(&cfg));
	ESP_ERROR_CHECK(esp_wifi_set_storage(WIFI_STORAGE_FLASH));

	ESP_ERROR_CHECK(esp_event_handler_register(WIFI_EVENT,
										ESP_EVENT_ANY_ID,
										&wifi_event_handler,
										NULL));
	ESP_ERROR_CHECK(esp_event_handler_register(IP_EVENT,
										IP_EVENT_STA_GOT_IP,
										&wifi_event_handler,
										NULL));
}

static void switch_task(void *arg)
{
	gpio_config_t io_conf = {
		.pin_bit_mask = (1ULL << SWITCH_GPIO),
		.mode = GPIO_MODE_INPUT,
		.pull_up_en = GPIO_PULLUP_ENABLE,
		.pull_down_en = GPIO_PULLDOWN_DISABLE,
		.intr_type = GPIO_INTR_DISABLE,
	};
	gpio_config(&io_conf);

	int last_switch_state = gpio_get_level(SWITCH_GPIO);

	while (1) {
		int current_state = gpio_get_level(SWITCH_GPIO);
		if (current_state != last_switch_state) {
			vTaskDelay(pdMS_TO_TICKS(50));
			if (gpio_get_level(SWITCH_GPIO) == current_state) {
				last_switch_state = current_state;
				relay_set(!s_light_on);
			}
		}
		vTaskDelay(pdMS_TO_TICKS(10));
	}
}

static esp_err_t options_handler(httpd_req_t *req)
{
	httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");
	httpd_resp_set_hdr(req, "Access-Control-Allow-Methods", "GET, POST, OPTIONS");
	httpd_resp_set_hdr(req, "Access-Control-Allow-Headers", "Content-Type");
	httpd_resp_send(req, NULL, 0);
	return ESP_OK;
}

static void reprovision_task(void *arg)
{
	(void)arg;

	wifi_reset_status_bits();
	ESP_LOGW(TAG, "Entering BLE provisioning mode on request");

	if (esp_wifi_disconnect() != ESP_OK) {
		ESP_LOGI(TAG, "Wi-Fi disconnect request issued before reprovisioning");
	}
	if (esp_wifi_stop() != ESP_OK) {
		ESP_LOGI(TAG, "Wi-Fi stop request issued before reprovisioning");
	}

	wifi_provisioning_start(true);
	wifi_reset_status_bits();

	if (!wifi_init_sta(false)) {
		ESP_LOGE(TAG, "Wi-Fi could not be established after reprovisioning");
	}

	s_reprovision_task_running = false;
	vTaskDelete(NULL);
}

static esp_err_t reprovision_handler(httpd_req_t *req)
{
	(void)req;
	httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");

	if (s_reprovision_task_running) {
		httpd_resp_send_err(req, HTTPD_400_BAD_REQUEST, "Provisioning is already running");
		return ESP_OK;
	}

	s_reprovision_task_running = true;
	BaseType_t task_created = xTaskCreate(reprovision_task, "reprovision_task", 6144, NULL, 10, NULL);
	if (task_created != pdPASS) {
		s_reprovision_task_running = false;
		httpd_resp_send_err(req, HTTPD_500_INTERNAL_SERVER_ERROR, "Failed to start reprovision task");
		return ESP_OK;
	}

	httpd_resp_set_type(req, "application/json");
	httpd_resp_sendstr(req, "{\"ok\":true,\"message\":\"Provisioning mode starting\"}");
	return ESP_OK;
}

static void relay_set(bool on)
{
	s_light_on = on;

	int level = on ? 1 : 0;
	if (RELAY_ACTIVE_LOW) {
		level = !level;
	}

	gpio_set_level(RELAY_GPIO, level);
	ESP_LOGI(TAG, "Relay state: %s", on ? "ON" : "OFF");
}

static bool get_device_uid(char *buffer, size_t buffer_size)
{
	if (buffer == NULL || buffer_size < 20) {
		return false;
	}

	uint8_t mac[6] = {0};
	if (esp_read_mac(mac, ESP_MAC_WIFI_STA) != ESP_OK) {
		return false;
	}

	int written = snprintf(
		buffer,
		buffer_size,
		"ESP32_%02X%02X%02X%02X%02X%02X",
		mac[0],
		mac[1],
		mac[2],
		mac[3],
		mac[4],
		mac[5]);

	return written > 0 && written < (int)buffer_size;
}

static void report_ip_to_backend(const esp_ip4_addr_t *ip_addr)
{
	if (ip_addr == NULL) {
		return;
	}

	char ip_str[16] = {0};
	snprintf(ip_str, sizeof(ip_str), IPSTR, IP2STR(ip_addr));

	char device_uid[32] = {0};
	if (!get_device_uid(device_uid, sizeof(device_uid))) {
		ESP_LOGE(TAG, "Failed to build device UID from MAC");
		return;
	}

	char payload[192] = {0};
	int written = snprintf(
		payload,
		sizeof(payload),
		"{\"deviceUid\":\"%s\",\"ipAddress\":\"%s\",\"name\":\"ESP32 Light\",\"deviceType\":\"light\"}",
		device_uid,
		ip_str);

	if (written < 0 || written >= (int)sizeof(payload)) {
		ESP_LOGE(TAG, "Heartbeat payload too long");
		return;
	}

	esp_http_client_config_t config = {
		.url = BACKEND_HEARTBEAT_URL,
		.method = HTTP_METHOD_POST,
		.timeout_ms = 4000,
	};

	ESP_LOGI(TAG, "Sending heartbeat to %s (server=%s)", BACKEND_HEARTBEAT_URL, CFG_SERVER_IP);

	for (int attempt = 1; attempt <= HEARTBEAT_MAX_RETRY; ++attempt) {
		esp_http_client_handle_t client = esp_http_client_init(&config);
		if (client == NULL) {
			ESP_LOGE(TAG, "Failed to init HTTP client for heartbeat");
			return;
		}

		esp_http_client_set_header(client, "Content-Type", "application/json");
		esp_http_client_set_post_field(client, payload, strlen(payload));

		esp_err_t err = esp_http_client_perform(client);
		int status = esp_http_client_get_status_code(client);
		esp_http_client_cleanup(client);

		if (err == ESP_OK && status >= 200 && status < 300) {
			ESP_LOGI(TAG, "Heartbeat sent, status=%d, ip=%s (attempt %d/%d)",
					 status,
					 ip_str,
					 attempt,
					 HEARTBEAT_MAX_RETRY);
			return;
		}

		ESP_LOGW(TAG,
				 "Heartbeat failed (attempt %d/%d), err=%s, status=%d",
				 attempt,
				 HEARTBEAT_MAX_RETRY,
				 esp_err_to_name(err),
				 status);

		if (attempt < HEARTBEAT_MAX_RETRY) {
			vTaskDelay(pdMS_TO_TICKS(HEARTBEAT_RETRY_DELAY_MS));
		}
	}
}

static esp_err_t state_handler(httpd_req_t *req)
{
	char response[64];
	int written = snprintf(response, sizeof(response), "{\"on\":%s}", s_light_on ? "true" : "false");
	if (written < 0 || written >= (int)sizeof(response)) {
		return ESP_FAIL;
	}

	httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");
	httpd_resp_set_type(req, "application/json");
	httpd_resp_send(req, response, HTTPD_RESP_USE_STRLEN);
	return ESP_OK;
}

static esp_err_t light_handler(httpd_req_t *req)
{
	httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");
	char query[64] = {0};
	if (httpd_req_get_url_query_str(req, query, sizeof(query)) != ESP_OK) {
		httpd_resp_send_err(req, HTTPD_400_BAD_REQUEST, "Missing query. Use /light?on=1 or /light?on=0");
		return ESP_FAIL;
	}

	char on_value[8] = {0};
	bool has_on = (httpd_query_key_value(query, "on", on_value, sizeof(on_value)) == ESP_OK);

	if (!has_on) {
		httpd_resp_send_err(req, HTTPD_400_BAD_REQUEST, "Missing 'on' parameter");
		return ESP_FAIL;
	}

	if (strcmp(on_value, "1") == 0 || strcasecmp(on_value, "true") == 0) {
		relay_set(true);
	} else if (strcmp(on_value, "0") == 0 || strcasecmp(on_value, "false") == 0) {
		relay_set(false);
	} else {
		httpd_resp_send_err(req, HTTPD_400_BAD_REQUEST, "Invalid on value. Use 1/0 or true/false");
		return ESP_FAIL;
	}

	return state_handler(req);
}

static httpd_handle_t start_webserver(void)
{
	httpd_config_t config = HTTPD_DEFAULT_CONFIG();
	httpd_handle_t server = NULL;

	if (httpd_start(&server, &config) == ESP_OK) {
		httpd_uri_t state_uri = {
			.uri = "/state",
			.method = HTTP_GET,
			.handler = state_handler,
			.user_ctx = NULL,
		};

		httpd_uri_t light_uri = {
			.uri = "/light",
			.method = HTTP_GET,
			.handler = light_handler,
			.user_ctx = NULL,
		};

		httpd_uri_t reprovision_uri = {
			.uri = "/provision/start",
			.method = HTTP_POST,
			.handler = reprovision_handler,
			.user_ctx = NULL,
		};

		httpd_uri_t options_state_uri = {
			.uri = "/state",
			.method = HTTP_OPTIONS,
			.handler = options_handler,
			.user_ctx = NULL,
		};

		httpd_uri_t options_light_uri = {
			.uri = "/light",
			.method = HTTP_OPTIONS,
			.handler = options_handler,
			.user_ctx = NULL,
		};

		httpd_uri_t options_reprovision_uri = {
			.uri = "/provision/start",
			.method = HTTP_OPTIONS,
			.handler = options_handler,
			.user_ctx = NULL,
		};

		httpd_register_uri_handler(server, &state_uri);
		httpd_register_uri_handler(server, &light_uri);
		httpd_register_uri_handler(server, &reprovision_uri);
		httpd_register_uri_handler(server, &options_state_uri);
		httpd_register_uri_handler(server, &options_light_uri);
		httpd_register_uri_handler(server, &options_reprovision_uri);

		ESP_LOGI(TAG, "HTTP server started");
		return server;
	}

	ESP_LOGE(TAG, "Failed to start HTTP server");
	return NULL;
}

static void wifi_event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data)
{
	if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) {
		esp_wifi_connect();
	} else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) {
		if (s_retry_num < WIFI_MAXIMUM_RETRY) {
			esp_wifi_connect();
			s_retry_num++;
			ESP_LOGI(TAG, "Retrying Wi-Fi connection...");
		} else {
			xEventGroupSetBits(s_wifi_event_group, WIFI_FAIL_BIT);
		}
		ESP_LOGW(TAG, "Wi-Fi disconnected");
	} else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) {
		ip_event_got_ip_t *event = (ip_event_got_ip_t *)event_data;
		ESP_LOGI(TAG, "Got IP: " IPSTR, IP2STR(&event->ip_info.ip));
		report_ip_to_backend(&event->ip_info.ip);
		s_retry_num = 0;
		xEventGroupSetBits(s_wifi_event_group, WIFI_CONNECTED_BIT);
	}
}

static bool wifi_init_sta(bool use_default_credentials)
{
	wifi_reset_status_bits();

	if (use_default_credentials) {
		wifi_config_t wifi_config = {0};
		strncpy((char *)wifi_config.sta.ssid, DEFAULT_WIFI_SSID, sizeof(wifi_config.sta.ssid));
		strncpy((char *)wifi_config.sta.password, DEFAULT_WIFI_PASS, sizeof(wifi_config.sta.password));
		wifi_config.sta.threshold.authmode = WIFI_AUTH_WPA2_PSK;
		wifi_config.sta.pmf_cfg.capable = true;
		wifi_config.sta.pmf_cfg.required = false;
		ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_STA, &wifi_config));
	}

	ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
	ESP_ERROR_CHECK(esp_wifi_start());

	ESP_LOGI(TAG, "wifi_init_sta finished");

	EventBits_t bits = xEventGroupWaitBits(s_wifi_event_group,
										   WIFI_CONNECTED_BIT | WIFI_FAIL_BIT,
										   pdFALSE,
										   pdFALSE,
									   pdMS_TO_TICKS(WIFI_CONNECT_TIMEOUT_MS));

	if (bits & WIFI_CONNECTED_BIT) {
		ESP_LOGI(TAG, "Connected to provisioned Wi-Fi network");
		return true;
	} else if (bits & WIFI_FAIL_BIT) {
		ESP_LOGE(TAG, "Failed to connect to provisioned Wi-Fi network");
		return false;
	} else {
		ESP_LOGE(TAG, "Wi-Fi connection timed out after %d ms", WIFI_CONNECT_TIMEOUT_MS);
		return false;
	}

}

static bool wifi_connect_with_ble_fallback(bool use_default_credentials)
{
	for (int attempt = 1; attempt <= WIFI_BOOT_CONNECT_ATTEMPTS_BEFORE_PROV; ++attempt) {
		ESP_LOGI(TAG,
				 "Wi-Fi connect attempt %d/%d",
				 attempt,
				 WIFI_BOOT_CONNECT_ATTEMPTS_BEFORE_PROV);

		if (wifi_init_sta(use_default_credentials)) {
			return true;
		}
	}

	ESP_LOGW(TAG,
			 "Wi-Fi failed after %d attempts, switching to BLE provisioning",
			 WIFI_BOOT_CONNECT_ATTEMPTS_BEFORE_PROV);
	wifi_provisioning_start(true);

	return wifi_init_sta(false);
}

static void wifi_provisioning_start(bool force_start)
{
	wifi_prov_mgr_config_t config = {
		.scheme = wifi_prov_scheme_ble,
		.scheme_event_handler = WIFI_PROV_SCHEME_BLE_EVENT_HANDLER_FREE_BTDM,
	};

	ESP_ERROR_CHECK(wifi_prov_mgr_init(config));

	bool provisioned = false;
	ESP_ERROR_CHECK(wifi_prov_mgr_is_provisioned(&provisioned));

	if (!provisioned || force_start) {
		if (force_start && provisioned) {
			ESP_LOGW(TAG, "Wi-Fi failed, starting BLE provisioning again");
		}

		wifi_reset_status_bits();

		if (force_start) {
			if (esp_wifi_disconnect() != ESP_OK) {
				ESP_LOGI(TAG, "Wi-Fi disconnect request issued before BLE provisioning");
			}
			if (esp_wifi_stop() != ESP_OK) {
				ESP_LOGI(TAG, "Wi-Fi stop request issued before BLE provisioning");
			}
		}

		ESP_ERROR_CHECK(esp_event_handler_register(WIFI_PROV_EVENT,
											ESP_EVENT_ANY_ID,
											&provisioning_event_handler,
											NULL));

		const char *service_name = PROV_SERVICE_NAME;
		const char *pop = PROV_POP;
		log_provisioning_inputs(service_name, pop);

		ESP_ERROR_CHECK(wifi_prov_mgr_start_provisioning(WIFI_PROV_SECURITY_1,
															 (const void *)pop,
															 service_name,
															 NULL));

		print_provisioning_qr(service_name, pop);
		xEventGroupWaitBits(s_wifi_event_group,
							WIFI_PROV_DONE_BIT,
							pdTRUE,
							pdFALSE,
							portMAX_DELAY);

		ESP_ERROR_CHECK(esp_event_handler_unregister(WIFI_PROV_EVENT,
											ESP_EVENT_ANY_ID,
											&provisioning_event_handler));
	} else {
		ESP_LOGI(TAG, "Device already provisioned, skipping BLE provisioning");
		wifi_prov_mgr_deinit();
	}
}

void app_main(void)
{
	esp_err_t ret = nvs_flash_init();
	if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
		ESP_ERROR_CHECK(nvs_flash_erase());
		ret = nvs_flash_init();
	}
	ESP_ERROR_CHECK(ret);

	wifi_init_base();

	if (s_wifi_event_group == NULL) {
		s_wifi_event_group = xEventGroupCreate();
	}

	gpio_config_t io_conf = {
		.pin_bit_mask = (1ULL << RELAY_GPIO),
		.mode = GPIO_MODE_OUTPUT,
		.pull_up_en = GPIO_PULLUP_DISABLE,
		.pull_down_en = GPIO_PULLDOWN_DISABLE,
		.intr_type = GPIO_INTR_DISABLE,
	};
	ESP_ERROR_CHECK(gpio_config(&io_conf));
	relay_set(false);

	if (USE_QR_PROVISIONING) {
		if (!wifi_connect_with_ble_fallback(false)) {
			ESP_LOGE(TAG, "Wi-Fi could not be established even after BLE provisioning");
		}
	} else {
		if (!wifi_connect_with_ble_fallback(true)) {
			ESP_LOGE(TAG, "Wi-Fi could not be established using default credentials or BLE provisioning");
		}
	}

	start_webserver();
	xTaskCreate(switch_task, "switch_task", 2048, NULL, 10, NULL);
}
