// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

package io.github.glitchvpn.glitch

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager

class RunBackgroundRefreshReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != ACTION_RUN_BACKGROUND_REFRESH) return
        val request = OneTimeWorkRequestBuilder<BackgroundRefreshWorker>()
            .setConstraints(BackgroundRefresh.constraints)
            .build()
        WorkManager.getInstance(context.applicationContext)
            .enqueueUniqueWork(WORK_NAME, ExistingWorkPolicy.REPLACE, request)
    }

    private companion object {
        // Also named in the debug AndroidManifest.xml's intent filter.
        const val ACTION_RUN_BACKGROUND_REFRESH = "io.github.glitchvpn.glitch.action.RUN_BACKGROUND_REFRESH"
        const val WORK_NAME = "background_refresh_debug"
    }
}
