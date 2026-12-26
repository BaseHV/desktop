/*
 * Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
 * SPDX-License-Identifier: GPL-3.0-only
 */
#include "UIBaseHVRelease.h"
#include <cstdio>

int main()
{
    using namespace UIBaseHVRelease;
    const QByteArray stable = R"({"draft":false,"prerelease":false,"tag_name":"basehv-v1.10.0"})";
    const struct
    {
        const char *pszInstalled;
        QByteArray data;
        Result expected;
    } cases[] =
    {
        { "", stable, Snapshot },
        { "basehv-v1.9.9", stable, Available },
        { "basehv-v1.10.0-rc.2", stable, Available },
        { "basehv-v1.10.0", stable, Current },
        { "basehv-v1.11.0-rc.1", stable, Ahead },
        { "basehv-v2.0.0", stable, Ahead },
        { "unknown", stable, Invalid },
        { "", "not json", Invalid },
        { "", "{}", Invalid },
        { "", QByteArray(stable).replace("false", "true"), Invalid },
        { "", QByteArray(stable).replace("1.10.0", "1.10.0-rc.1"), Invalid },
        { "", QByteArray(stable).replace("basehv-v", "v"), Invalid },
        { "", QByteArray(stable).replace("1.10.0", "1.2.3/other"), Invalid },
        { "", QByteArray(stable).replace("1.10.0", "99999999999.0.0"), Invalid }
    };
    int i = 0;
    for (const auto &test : cases)
    {
        QString strLatest;
        if (compare(QString::fromLatin1(test.pszInstalled), test.data, strLatest) != test.expected
            || (test.expected != Invalid && strLatest != "1.10.0"))
        {
            std::fprintf(stderr, "Release case %d failed\n", i);
            return 1;
        }
        ++i;
    }
    std::printf("%d GitHub release cases passed\n", i);
    return 0;
}
