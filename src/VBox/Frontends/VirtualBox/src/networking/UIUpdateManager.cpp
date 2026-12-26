/* $Id: UIUpdateManager.cpp 113262 2026-03-04 20:12:57Z sergey.dubov@oracle.com $ */
/** @file
 * VBox Qt GUI - UIUpdateManager class implementation.
 */

/*
 * Copyright (C) 2006-2026 Oracle and/or its affiliates.
 * Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
 *
 * This file is part of VirtualBox base platform packages, as
 * available from https://www.virtualbox.org.
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation, in version 3 of the
 * License.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, see <https://www.gnu.org/licenses>.
 *
 * SPDX-License-Identifier: GPL-3.0-only
 */

/* Qt includes: */
#include <QApplication>
#include <QMessageBox>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QPushButton>
#include <QTimer>

/* GUI includes: */
#include "UIBaseHVRelease.h"
#include "UICommon.h"
#include "UIUpdateManager.h"

#define BASEHV_STRINGIFY_INNER(a_Tag) #a_Tag
#define BASEHV_STRINGIFY(a_Tag) BASEHV_STRINGIFY_INNER(a_Tag)

/* static */
UIUpdateManager *UIUpdateManager::s_pInstance = 0;

UIUpdateManager::UIUpdateManager()
    : m_fEPInstallationRequested(false)
{
    s_pInstance = this;
}

UIUpdateManager::~UIUpdateManager()
{
    delete m_pDialog.data();
    s_pInstance = 0;
}

/* static */
void UIUpdateManager::schedule()
{
    /* Ensure instance is NOT created: */
    if (s_pInstance)
        return;

    /* Create instance: */
    new UIUpdateManager;
}

/* static */
void UIUpdateManager::shutdown()
{
    /* Ensure instance is created: */
    if (!s_pInstance)
        return;

    /* Delete instance: */
    delete s_pInstance;
}

void UIUpdateManager::sltCheckIfUpdateIsNecessary(bool fForcedCall /* = false */)
{
    if (fForcedCall)
        sltForceCheck();
}

void UIUpdateManager::sltForceCheck()
{
    if (m_pDialog)
    {
        m_pDialog->raise();
        m_pDialog->activateWindow();
        return;
    }

    QMessageBox *pBox = new QMessageBox(QMessageBox::Information, tr("BaseHV Desktop Updates"),
                                        tr("Checking GitHub for the latest stable release..."),
                                        QMessageBox::Cancel, QApplication::activeWindow());
    m_pDialog = pBox;
    pBox->setAttribute(Qt::WA_DeleteOnClose);
    pBox->setTextFormat(Qt::PlainText);
    pBox->setWindowModality(Qt::NonModal);
    pBox->show();

    QNetworkAccessManager *pManager = new QNetworkAccessManager(pBox);
    QNetworkRequest request(QUrl(QStringLiteral("https://api.github.com/repos/BaseHV/desktop/releases/latest")));
    request.setRawHeader("User-Agent", "BaseHV-Desktop");
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::ManualRedirectPolicy);
    QNetworkReply *pReply = pManager->get(request);
    const qint64 cbLimit = 1024 * 1024;
    pReply->setReadBufferSize(cbLimit + 1);
    connect(pReply, &QIODevice::readyRead, pReply, [pReply]()
    {
        if (pReply->bytesAvailable() > cbLimit)
            pReply->abort();
    });
    QTimer::singleShot(15000, pReply, &QNetworkReply::abort);
    connect(pReply, &QNetworkReply::finished, pBox, [pBox, pReply]()
    {
        pReply->deleteLater();
        const int iStatus = pReply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        QString strMessage = tr("Could not check for updates. Check your connection and try again.");
        if (iStatus == 404)
            strMessage = tr("No stable BaseHV Desktop release was found on GitHub.");
        else if (iStatus == 403 || iStatus == 429)
            strMessage = tr("GitHub declined the update check. Please try again later.");
        else if (iStatus == 200 && pReply->error() == QNetworkReply::NoError && pReply->bytesAvailable() <= cbLimit)
        {
            QString strInstalled;
#ifdef BASEHV_RELEASE_TAG
            strInstalled = QString::fromLatin1(BASEHV_STRINGIFY(BASEHV_RELEASE_TAG));
#endif
            QString strLatest;
            switch (UIBaseHVRelease::compare(strInstalled, pReply->readAll(), strLatest))
            {
                case UIBaseHVRelease::Available:
                    strMessage = tr("BaseHV Desktop %1 is available. Installed build: %2.").arg(strLatest, strInstalled);
                    break;
                case UIBaseHVRelease::Current:
                    strMessage = tr("BaseHV Desktop %1 is up to date.").arg(strLatest);
                    break;
                case UIBaseHVRelease::Ahead:
                    strMessage = tr("Your build is newer than the latest stable release (%1).").arg(strLatest);
                    break;
                case UIBaseHVRelease::Snapshot:
                    strMessage = tr("This is a development build. The latest stable release is %1.").arg(strLatest);
                    break;
                case UIBaseHVRelease::Invalid:
                    strMessage = tr("Could not verify the release version. Review the releases on GitHub.");
                    break;
            }
        }
        pBox->setText(strMessage);
        pBox->setStandardButtons(QMessageBox::Close);
        QPushButton *pView = pBox->addButton(tr("View Releases"), QMessageBox::ActionRole);
        connect(pView, &QPushButton::clicked, pBox, []()
        {
            uiCommon().openURL("https://github.com/BaseHV/desktop/releases");
        });
    });
}
