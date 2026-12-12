#include <microhttpd.h>

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define DEFAULT_PORT 8080U

static enum MHD_Result queue_json(
    struct MHD_Connection *connection,
    unsigned int status_code,
    const char *body
) {
    struct MHD_Response *response = MHD_create_response_from_buffer(
        strlen(body),
        (void *)body,
        MHD_RESPMEM_PERSISTENT
    );

    if (response == NULL) {
        return MHD_NO;
    }

    (void)MHD_add_response_header(
        response,
        "Content-Type",
        "application/json; charset=utf-8"
    );
    (void)MHD_add_response_header(response, "Cache-Control", "no-store");

    const enum MHD_Result result = MHD_queue_response(
        connection,
        status_code,
        response
    );

    MHD_destroy_response(response);
    return result;
}

static enum MHD_Result request_handler(
    void *cls,
    struct MHD_Connection *connection,
    const char *url,
    const char *method,
    const char *version,
    const char *upload_data,
    size_t *upload_data_size,
    void **request_state
) {
    (void)cls;
    (void)version;
    (void)upload_data;
    (void)request_state;

    if (*upload_data_size > 0U) {
        *upload_data_size = 0U;
        return MHD_YES;
    }

    if (strcmp(method, MHD_HTTP_METHOD_GET) == 0 &&
        strcmp(url, "/health") == 0) {
        static const char health_body[] =
            "{\"service\":\"linkeout-c-api\","
            "\"status\":\"ok\","
            "\"language\":\"C\"}";

        return queue_json(connection, MHD_HTTP_OK, health_body);
    }

    static const char not_found_body[] =
        "{\"error\":\"not_found\","
        "\"message\":\"The requested route does not exist.\"}";

    return queue_json(connection, MHD_HTTP_NOT_FOUND, not_found_body);
}

static unsigned int configured_port(void) {
    const char *value = getenv("PORT");
    char *end = NULL;
    unsigned long parsed_port;

    if (value == NULL || value[0] == '\0') {
        return DEFAULT_PORT;
    }

    parsed_port = strtoul(value, &end, 10);
    if (end == value || *end != '\0' ||
        parsed_port == 0UL || parsed_port > 65535UL) {
        fprintf(stderr, "Invalid PORT value; using %u.\n", DEFAULT_PORT);
        return DEFAULT_PORT;
    }

    return (unsigned int)parsed_port;
}

int main(void) {
    const unsigned int port = configured_port();

    struct MHD_Daemon *daemon = MHD_start_daemon(
        MHD_USE_INTERNAL_POLLING_THREAD,
        (uint16_t)port,
        NULL,
        NULL,
        &request_handler,
        NULL,
        MHD_OPTION_END
    );

    if (daemon == NULL) {
        fprintf(stderr, "Could not start Linkeout API on port %u.\n", port);
        return EXIT_FAILURE;
    }

    printf("Linkeout C API listening on http://localhost:%u\n", port);
    printf("Press Enter to stop the service.\n");

    (void)getchar();
    MHD_stop_daemon(daemon);

    return EXIT_SUCCESS;
}
