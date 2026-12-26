/** @file
 * BaseHV Desktop - stable GitHub release comparison.
 */
/*
 * Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
 * SPDX-License-Identifier: GPL-3.0-only
 */
#ifndef FEQT_INCLUDED_SRC_networking_UIBaseHVRelease_h
#define FEQT_INCLUDED_SRC_networking_UIBaseHVRelease_h

#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QVersionNumber>

/** Parse only the tag format emitted by the Desktop release workflow. */
namespace UIBaseHVRelease
{
    enum Result { Invalid, Snapshot, Current, Ahead, Available };

    /** Compare the installed tag to a stable release. Never follow URLs from the response. */
    inline Result compare(const QString &strInstalled, const QByteArray &data, QString &strLatest)
    {
        strLatest.clear();
        const QJsonObject obj = QJsonDocument::fromJson(data).object();
        if (obj.value("draft").toBool(true) || obj.value("prerelease").toBool(true))
            return Invalid;

        const QRegularExpression pattern(QStringLiteral(
            "\\Abasehv-v([0-9]{1,9}\\.[0-9]{1,9}\\.[0-9]{1,9})(-rc\\.[0-9]{1,9})?\\z"));
        const QRegularExpressionMatch latest = pattern.match(obj.value("tag_name").toString());
        if (!latest.hasMatch() || latest.hasCaptured(2))
            return Invalid;
        strLatest = latest.captured(1);

        if (strInstalled.isEmpty())
            return Snapshot;
        const QRegularExpressionMatch installed = pattern.match(strInstalled);
        if (!installed.hasMatch())
            return Invalid;

        const int iDiff = QVersionNumber::compare(QVersionNumber::fromString(strLatest),
                                                 QVersionNumber::fromString(installed.captured(1)));
        if (iDiff > 0 || (iDiff == 0 && installed.hasCaptured(2)))
            return Available;
        return iDiff == 0 ? Current : Ahead;
    }
}

#endif /* !FEQT_INCLUDED_SRC_networking_UIBaseHVRelease_h */
