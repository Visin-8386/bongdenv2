idf_component_register(
    SRCS "main.c"
    INCLUDE_DIRS "."
    REQUIRES esp_wifi esp_event esp_netif esp_http_server esp_http_client nvs_flash driver wifi_provisioning bt
)

# ── Auto-read SERVER_IP & BACKEND_PORT from root .env ──────────────
set(ENV_FILE "${CMAKE_SOURCE_DIR}/.env")
if(EXISTS "${ENV_FILE}")
    file(STRINGS "${ENV_FILE}" _env_lines)
    foreach(_line ${_env_lines})
        # skip comments and blank lines
        if(_line MATCHES "^[ \t]*#" OR _line STREQUAL "")
            continue()
        endif()
        if(_line MATCHES "^SERVER_IP=(.+)$")
            set(ENV_SERVER_IP "${CMAKE_MATCH_1}")
        elseif(_line MATCHES "^BACKEND_PORT=(.+)$")
            set(ENV_BACKEND_PORT "${CMAKE_MATCH_1}")
        endif()
    endforeach()

    if(DEFINED ENV_SERVER_IP)
        target_compile_definitions(${COMPONENT_LIB} PRIVATE
            CFG_SERVER_IP_FROM_ENV="${ENV_SERVER_IP}"
        )
        message(STATUS "[.env] SERVER_IP = ${ENV_SERVER_IP}")
    endif()
    if(DEFINED ENV_BACKEND_PORT)
        target_compile_definitions(${COMPONENT_LIB} PRIVATE
            CFG_BACKEND_PORT_FROM_ENV="${ENV_BACKEND_PORT}"
        )
        message(STATUS "[.env] BACKEND_PORT = ${ENV_BACKEND_PORT}")
    endif()
else()
    message(WARNING ".env not found at ${ENV_FILE}, using defaults in runtime_config.h")
endif()
