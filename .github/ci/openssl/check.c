/* Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
 * SPDX-License-Identifier: GPL-3.0-only
 */
#include <openssl/ssl.h>
#include <stdio.h>

int main(void)
{
    SSL_CTX *ctx = SSL_CTX_new(TLS_client_method());
    if (!ctx)
        return 1;
    SSL_CTX_free(ctx);
    puts(OpenSSL_version(OPENSSL_VERSION));
    return OpenSSL_version_num() == OPENSSL_VERSION_NUMBER ? 0 : 1;
}
